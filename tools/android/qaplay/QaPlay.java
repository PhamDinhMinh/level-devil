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
import android.view.MotionEvent;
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
import java.util.LinkedHashMap;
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
 * - Touch input (touch controls QA): multi-pointer MotionEvents from SOURCE_TOUCHSCREEN, injected the same
 *   way, in display pixels of the current orientation. Each pointer id stays down until its tup, so
 *   holds, second fingers and slides are real multi-touch for the game.
 *
 * Script: press K.. | release K.. | hold SEC K.. | wait SEC | clear   (same as hid_keys.py)
 *         tdown ID X Y | tmove ID X Y | tup ID | tslide ID X1 Y1 X2 Y2 SEC [STEPS]   (touch; tslide moves
 *         an already-down pointer in STEPS moves, default 12, over SEC and advances the clock)
 *         ttap X Y [SEC]  (tdown + tup after SEC, default 0.08, on the lowest free id; advances the clock)
 *         sync X0 X1 Y RMIN RMAX [TIMEOUT]   closed loop (reference research, moving hazards): wait until a
 *         captured frame shows a pixel with RMIN <= red <= RMAX on screen row Y between X0 and X1 (full-screen
 *         px), then time every later step from that frame's timestamp, like a player reacting to what he
 *         sees. Logs "SYNC <frame_ns> <x>" or "SYNC TIMEOUT" (then continues on the clock).
 *         free X0 X1 Y1[,Y2..] RMIN RMAX [TIMEOUT]   the reverse: wait until a captured frame shows NO pixel with
 *         RMIN <= red <= RMAX on any of the rows Y1, Y2.. between X0 and X1 (a lane clear of falling hazards),
 *         then time later steps from that frame. Logs "FREE <frame_ns>" or "FREE TIMEOUT".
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
        int touch = 0, id; float x, y;   // touch: 1 down, 2 move, 3 up
        int[] sync; double timeout;      // sync / free step: x0 x1 rmin rmax mode(0 sync, 1 free) y1 [y2..]
        Step(double t, String key, boolean down) { this.t = t; this.key = key; this.down = down; }
        static Step touch(double t, int kind, int id, float x, float y) {
            Step s = new Step(t, null, kind != 3); s.touch = kind; s.id = id; s.x = x; s.y = y; return s; } }

    static final LinkedHashMap<Integer, float[]> PTRS = new LinkedHashMap<>();
    static long touchDown;

    static void sendTouch(Object im, Method inject, Step s) throws Exception {
        int action;
        if (s.touch == 1) {
            PTRS.put(s.id, new float[]{s.x, s.y});
            if (PTRS.size() == 1) { touchDown = SystemClock.uptimeMillis(); action = MotionEvent.ACTION_DOWN; }
            else action = MotionEvent.ACTION_POINTER_DOWN | (index(s.id) << MotionEvent.ACTION_POINTER_INDEX_SHIFT);
        } else if (s.touch == 2) {
            PTRS.put(s.id, new float[]{s.x, s.y});
            action = MotionEvent.ACTION_MOVE;
        } else {
            action = PTRS.size() == 1 ? MotionEvent.ACTION_UP
                    : MotionEvent.ACTION_POINTER_UP | (index(s.id) << MotionEvent.ACTION_POINTER_INDEX_SHIFT);
        }
        int n = PTRS.size(), i = 0;
        MotionEvent.PointerProperties[] pp = new MotionEvent.PointerProperties[n];
        MotionEvent.PointerCoords[] pc = new MotionEvent.PointerCoords[n];
        for (Map.Entry<Integer, float[]> e : PTRS.entrySet()) {
            pp[i] = new MotionEvent.PointerProperties(); pp[i].id = e.getKey(); pp[i].toolType = MotionEvent.TOOL_TYPE_FINGER;
            pc[i] = new MotionEvent.PointerCoords(); pc[i].x = e.getValue()[0]; pc[i].y = e.getValue()[1];
            pc[i].pressure = 1f; pc[i].size = 0.05f; i++;
        }
        MotionEvent ev = MotionEvent.obtain(touchDown, SystemClock.uptimeMillis(), action, n, pp, pc, 0, 0, 1f, 1f,
                0, 0, InputDevice.SOURCE_TOUCHSCREEN, 0);
        inject.invoke(im, ev, 0);   // INJECT_INPUT_EVENT_MODE_ASYNC
        ev.recycle();
        if (s.touch == 3) PTRS.remove(s.id);
    }

    static int index(int id) { int i = 0; for (Integer k : PTRS.keySet()) { if (k == id) return i; i++; } return -1; }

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
            if (s.sync != null) {
                waitUntil(t0 + (long) (s.t * 1e9));
                long hit = cap.waitFor(s.sync, (long) (s.timeout * 1e9));
                String tag = s.sync[4] == 1 ? "FREE" : "SYNC";
                if (hit > 0) { t0 = hit - (long) (s.t * 1e9); log.println(tag + " " + hit + " " + cap.syncX + " plan_ms " + Math.round(s.t * 1000)); }
                else log.println(tag + " TIMEOUT plan_ms " + Math.round(s.t * 1000));
                continue;
            }
            waitUntil(t0 + (long) (s.t * 1e9));
            if (s.touch != 0) {
                long before = System.nanoTime();
                sendTouch(im, inject, s);
                log.println("TOUCH " + before + " " + (s.touch == 1 ? "DOWN" : s.touch == 2 ? "MOVE" : "UP") + " " + s.id
                        + " " + Math.round(s.x) + " " + Math.round(s.y) + " plan_ms " + Math.round(s.t * 1000)
                        + " late_us " + (before - t0 - (long) (s.t * 1e9)) / 1000);
                continue;
            }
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
        LinkedHashMap<Integer, float[]> tdown = new LinkedHashMap<>();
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
                    case "sync": { Step st = new Step(t, null, false);
                        st.sync = new int[]{Integer.parseInt(p[1]), Integer.parseInt(p[2]),
                                Integer.parseInt(p[4]), Integer.parseInt(p[5]), 0, Integer.parseInt(p[3])};
                        st.timeout = p.length > 6 ? Double.parseDouble(p[6]) : 10.0; steps.add(st); break; }
                    case "free": { Step st = new Step(t, null, false);
                        String[] ys = p[3].split(",");
                        st.sync = new int[5 + ys.length];
                        st.sync[0] = Integer.parseInt(p[1]); st.sync[1] = Integer.parseInt(p[2]);
                        st.sync[2] = Integer.parseInt(p[4]); st.sync[3] = Integer.parseInt(p[5]); st.sync[4] = 1;
                        for (int k = 0; k < ys.length; k++) st.sync[5 + k] = Integer.parseInt(ys[k]);
                        st.timeout = p.length > 6 ? Double.parseDouble(p[6]) : 10.0; steps.add(st); break; }
                    case "clear": for (String k : down) steps.add(new Step(t, k, false)); down.clear();
                        for (Integer id : tdown.keySet()) steps.add(Step.touch(t, 3, id, 0, 0)); tdown.clear(); break;
                    case "tdown": { int id = Integer.parseInt(p[1]); float x = Float.parseFloat(p[2]), y = Float.parseFloat(p[3]);
                        if (tdown.containsKey(id)) throw new IllegalArgumentException("pointer already down: " + raw);
                        tdown.put(id, new float[]{x, y}); steps.add(Step.touch(t, 1, id, x, y)); break; }
                    case "tmove": { int id = Integer.parseInt(p[1]); float x = Float.parseFloat(p[2]), y = Float.parseFloat(p[3]);
                        if (!tdown.containsKey(id)) throw new IllegalArgumentException("pointer not down: " + raw);
                        tdown.put(id, new float[]{x, y}); steps.add(Step.touch(t, 2, id, x, y)); break; }
                    case "tup": { int id = Integer.parseInt(p[1]);
                        if (tdown.remove(id) == null) throw new IllegalArgumentException("pointer not down: " + raw);
                        steps.add(Step.touch(t, 3, id, 0, 0)); break; }
                    case "tslide": { int id = Integer.parseInt(p[1]);
                        if (!tdown.containsKey(id)) throw new IllegalArgumentException("pointer not down: " + raw);
                        float x1 = Float.parseFloat(p[2]), y1 = Float.parseFloat(p[3]), x2 = Float.parseFloat(p[4]), y2 = Float.parseFloat(p[5]);
                        double d = Double.parseDouble(p[6]); int n = p.length > 7 ? Integer.parseInt(p[7]) : 12;
                        for (int k = 1; k <= n; k++) {
                            float f = (float) k / n;
                            steps.add(Step.touch(t + d * k / n, 2, id, x1 + (x2 - x1) * f, y1 + (y2 - y1) * f));
                        }
                        tdown.put(id, new float[]{x2, y2}); t += d; break; }
                    case "ttap": { int id = 0; while (tdown.containsKey(id)) id++;   // lowest free id, like a real finger
                        float x = Float.parseFloat(p[1]), y = Float.parseFloat(p[2]);
                        double d = p.length > 3 ? Double.parseDouble(p[3]) : 0.08;
                        steps.add(Step.touch(t, 1, id, x, y)); steps.add(Step.touch(t + d, 3, id, 0, 0)); t += d; break; }
                    default: throw new IllegalArgumentException("unknown command: " + raw);
                }
            }
        }
        for (String k : down) steps.add(new Step(t, k, false));
        for (Integer id : tdown.keySet()) steps.add(Step.touch(t, 3, id, 0, 0));
        steps.sort((a, b) -> Double.compare(a.t, b.t));   // stable: same-time steps keep script order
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
        volatile int[] want;            // armed sync condition (full-screen px)
        volatile long syncTs;
        volatile int syncX;

        /** Blocks until a frame after now matches want, returns its timestamp (0 on timeout). */
        long waitFor(int[] cond, long timeoutNs) throws InterruptedException {
            syncTs = 0; want = cond;
            long end = System.nanoTime() + timeoutNs;
            while (syncTs == 0 && System.nanoTime() < end) Thread.sleep(1);
            want = null;
            return syncTs;
        }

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
                Image.Plane pl = img.getPlanes()[0];
                ByteBuffer b = pl.getBuffer();
                int stride = pl.getRowStride();
                long ts = img.getTimestamp();
                int[] c = want;
                if (c != null && syncTs == 0) {
                    boolean any = false;
                    int x0 = (int) ((long) c[0] * cw / w), x1 = Math.min(cw - 1, (int) ((long) c[1] * cw / w));
                    for (int k = 5; k < c.length && !any; k++) {
                        int yy = Math.min(ch - 1, (int) ((long) c[k] * ch / h));
                        for (int xx = x0; xx <= x1; xx++) {
                            int red = b.get(yy * stride + xx * 4) & 0xff;
                            if (red >= c[2] && red <= c[3]) { syncX = (int) ((long) xx * w / cw); any = true; break; }
                        }
                    }
                    if (any == (c[4] == 0)) syncTs = ts;   // sync: a match appeared; free: no match on any row
                }
                if (seen++ % every != 0 && !(c != null && syncTs == ts)) return;   // keep the frame a sync / free matched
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
