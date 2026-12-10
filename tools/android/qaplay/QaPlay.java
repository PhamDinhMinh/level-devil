import android.graphics.PixelFormat;
import android.graphics.Rect;
import android.hardware.input.InputManager;
import android.media.Image;
import android.media.ImageReader;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.IBinder;
import android.os.SystemClock;
import android.view.InputDevice;
import android.view.InputEvent;
import android.view.KeyCharacterMap;
import android.view.KeyEvent;
import android.view.Surface;

import java.io.BufferedOutputStream;
import java.io.BufferedReader;
import java.io.FileOutputStream;
import java.io.FileReader;
import java.io.PrintStream;
import java.lang.reflect.Method;
import java.nio.ByteBuffer;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;

/**
 * Device QA player, run as the adb shell user through app_process (no root, no app install):
 *
 *   CLASSPATH=/data/local/tmp/qaplay.jar app_process / QaPlay --out DIR --size W H \
 *       [--script FILE] [--scale 0.2] [--lead 0.4] [--tail 1.0] [--every 1]
 *
 * - Key input: KeyEvents injected through InputManager (what the `input` command uses), but with
 *   separate DOWN and UP at scheduled times, so keys can be held and combined (run + jump).
 *   Scheduling is absolute on System.nanoTime() with a final spin: sub-millisecond jitter.
 * - Capture: a mirrored virtual display at a reduced size read through ImageReader at the display
 *   rate (60 Hz). Each frame keeps its SurfaceFlinger timestamp (CLOCK_MONOTONIC, same clock as
 *   System.nanoTime), so frames and inputs share one time base.
 * - Output: DIR/frames.bin (per frame: int64 timestamp_ns + W*H*4 RGBA) and DIR/log.txt.
 *
 * Script: press K.. | release K.. | hold SEC K.. | wait SEC | clear   (same as hid_keys.py)
 * Keys: right left up down space enter esc a d w s z x
 */
public final class QaPlay {
    static final Map<String, Integer> KEYS = new HashMap<>();
    static {
        KEYS.put("right", KeyEvent.KEYCODE_DPAD_RIGHT); KEYS.put("left", KeyEvent.KEYCODE_DPAD_LEFT);
        KEYS.put("up", KeyEvent.KEYCODE_DPAD_UP); KEYS.put("down", KeyEvent.KEYCODE_DPAD_DOWN);
        KEYS.put("space", KeyEvent.KEYCODE_SPACE); KEYS.put("enter", KeyEvent.KEYCODE_ENTER);
        KEYS.put("esc", KeyEvent.KEYCODE_ESCAPE); KEYS.put("a", KeyEvent.KEYCODE_A);
        KEYS.put("d", KeyEvent.KEYCODE_D); KEYS.put("w", KeyEvent.KEYCODE_W);
        KEYS.put("s", KeyEvent.KEYCODE_S); KEYS.put("z", KeyEvent.KEYCODE_Z);
        KEYS.put("x", KeyEvent.KEYCODE_X);
    }

    static final class Step { final double t; final String key; final boolean down;
        Step(double t, String key, boolean down) { this.t = t; this.key = key; this.down = down; } }

    static PrintStream log;
    static long t0;
    static double total;   // script length including trailing waits

    public static void main(String[] args) throws Exception {
        String out = null, script = null;
        int w = 0, h = 0, every = 1;
        double scale = 0.2, lead = 0.4, tail = 1.0;
        for (int i = 0; i < args.length; i++) {
            switch (args[i]) {
                case "--out": out = args[++i]; break;
                case "--script": script = args[++i]; break;
                case "--size": w = Integer.parseInt(args[++i]); h = Integer.parseInt(args[++i]); break;
                case "--scale": scale = Double.parseDouble(args[++i]); break;
                case "--lead": lead = Double.parseDouble(args[++i]); break;
                case "--tail": tail = Double.parseDouble(args[++i]); break;
                case "--every": every = Integer.parseInt(args[++i]); break;
                default: throw new IllegalArgumentException("unknown arg " + args[i]);
            }
        }
        if (out == null || w == 0) throw new IllegalArgumentException("--out DIR --size W H required");
        log = new PrintStream(new FileOutputStream(out + "/log.txt"), true);
        List<Step> steps = script == null ? new ArrayList<>() : compile(script);
        double length = Math.max(total, steps.isEmpty() ? 0 : steps.get(steps.size() - 1).t);

        int cw = (int) Math.round(w * scale) & ~1, ch = (int) Math.round(h * scale) & ~1;
        Capture cap = new Capture(w, h, cw, ch, every, out + "/frames.bin");
        log.println("START size " + w + "x" + h + " capture " + cw + "x" + ch + " every " + every);
        cap.start();

        Object im = InputManager.class.getMethod("getInstance").invoke(null);
        Method inject = InputManager.class.getMethod("injectInputEvent", InputEvent.class, int.class);

        t0 = System.nanoTime() + (long) (lead * 1e9);
        log.println("T0 " + t0);
        long downTime = SystemClock.uptimeMillis();
        for (Step s : steps) {
            waitUntil(t0 + (long) (s.t * 1e9));
            long now = SystemClock.uptimeMillis();
            KeyEvent ev = new KeyEvent(downTime, now, s.down ? KeyEvent.ACTION_DOWN : KeyEvent.ACTION_UP,
                    KEYS.get(s.key), 0, 0, KeyCharacterMap.VIRTUAL_KEYBOARD, 0, 0, InputDevice.SOURCE_KEYBOARD);
            long before = System.nanoTime();
            inject.invoke(im, ev, 0);   // INJECT_INPUT_EVENT_MODE_ASYNC
            log.println("KEY " + before + " " + (s.down ? "DOWN " : "UP ") + s.key + " plan_ms " + Math.round(s.t * 1000)
                    + " late_us " + (before - t0 - (long) (s.t * 1e9)) / 1000);
        }
        waitUntil(t0 + (long) ((length + tail) * 1e9));
        cap.stop();
        log.println("END frames " + cap.frames + " dropped_busy " + cap.busy);
        System.exit(0);
    }

    static void waitUntil(long target) throws InterruptedException {
        long left;
        while ((left = target - System.nanoTime()) > 2_000_000) Thread.sleep((left - 1_500_000) / 1_000_000);
        while (System.nanoTime() < target) { /* spin the last ~1.5 ms */ }
    }

    static List<Step> compile(String path) throws Exception {
        List<Step> steps = new ArrayList<>();
        TreeSet<String> down = new TreeSet<>();
        double t = 0;
        try (BufferedReader r = new BufferedReader(new FileReader(path))) {
            String raw;
            while ((raw = r.readLine()) != null) {
                String line = raw.split("#", 2)[0].trim();
                if (line.isEmpty()) continue;
                String[] p = line.split("\\s+");
                switch (p[0]) {
                    case "press": for (int i = 1; i < p.length; i++) { key(p[i]); if (down.add(p[i])) steps.add(new Step(t, p[i], true)); } break;
                    case "release": for (int i = 1; i < p.length; i++) { key(p[i]); if (down.remove(p[i])) steps.add(new Step(t, p[i], false)); } break;
                    case "hold": {
                        double d = Double.parseDouble(p[1]);
                        for (int i = 2; i < p.length; i++) { key(p[i]); if (down.add(p[i])) steps.add(new Step(t, p[i], true)); }
                        t += d;
                        for (int i = 2; i < p.length; i++) { if (down.remove(p[i])) steps.add(new Step(t, p[i], false)); }
                        break;
                    }
                    case "wait": t += Double.parseDouble(p[1]); break;
                    case "clear": for (String k : down) steps.add(new Step(t, k, false)); down.clear(); break;
                    default: throw new IllegalArgumentException("unknown command: " + raw);
                }
            }
        }
        for (String k : down) steps.add(new Step(t, k, false));
        total = t;
        return steps;
    }

    static void key(String k) { if (!KEYS.containsKey(k)) throw new IllegalArgumentException("unknown key " + k); }

    /** Mirrors the main display into an ImageReader through a hidden SurfaceControl display (as scrcpy does). */
    static final class Capture {
        final int w, h, cw, ch, every;
        final ImageReader reader;
        final BufferedOutputStream os;
        final HandlerThread thread = new HandlerThread("capture");
        final byte[] row;
        IBinder display;
        volatile int frames, busy, seen;

        Capture(int w, int h, int cw, int ch, int every, String path) throws Exception {
            this.w = w; this.h = h; this.cw = cw; this.ch = ch; this.every = every;
            reader = ImageReader.newInstance(cw, ch, PixelFormat.RGBA_8888, 4);
            os = new BufferedOutputStream(new FileOutputStream(path), 1 << 20);
            row = new byte[cw * 4];
        }

        void start() throws Exception {
            thread.start();
            Handler handler = new Handler(thread.getLooper());
            reader.setOnImageAvailableListener(r -> onImage(r), handler);
            Class<?> sc = Class.forName("android.view.SurfaceControl");
            display = (IBinder) sc.getMethod("createDisplay", String.class, boolean.class).invoke(null, "qaplay", false);
            sc.getMethod("openTransaction").invoke(null);
            try {
                sc.getMethod("setDisplaySurface", IBinder.class, Surface.class).invoke(null, display, reader.getSurface());
                sc.getMethod("setDisplayProjection", IBinder.class, int.class, Rect.class, Rect.class)
                        .invoke(null, display, 0, new Rect(0, 0, w, h), new Rect(0, 0, cw, ch));
                sc.getMethod("setDisplayLayerStack", IBinder.class, int.class).invoke(null, display, 0);
            } finally {
                sc.getMethod("closeTransaction").invoke(null);
            }
        }

        void onImage(ImageReader r) {
            Image img = r.acquireNextImage();
            if (img == null) return;
            try {
                if (seen++ % every != 0) return;
                Image.Plane pl = img.getPlanes()[0];
                ByteBuffer b = pl.getBuffer();
                int stride = pl.getRowStride();
                long ts = img.getTimestamp();
                for (int i = 7; i >= 0; i--) os.write((int) (ts >>> (8 * i)) & 0xff);
                for (int y = 0; y < ch; y++) { b.position(y * stride); b.get(row, 0, cw * 4); os.write(row); }
                frames++;
            } catch (Exception e) {
                busy++;
            } finally {
                img.close();
            }
        }

        void stop() throws Exception {
            Class<?> sc = Class.forName("android.view.SurfaceControl");
            sc.getMethod("destroyDisplay", IBinder.class).invoke(null, display);
            thread.quitSafely();
            thread.join(500);
            synchronized (this) { os.flush(); os.close(); }
            reader.close();
        }
    }
}
