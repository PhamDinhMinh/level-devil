"""Procedurally synthesise the prototype SFX and music loop (original, CC0).

No samples from any other game are used. Run: python3 tools/gen_audio.py
"""
import math, random, struct, wave, os

SR = 22050
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
random.seed(7)

def write(path, samples):
    with wave.open(os.path.join(ROOT, path), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32000)) for s in samples))

def env(i, n, a=0.005, r=0.6):
    t = i / SR; dur = n / SR
    att = min(1.0, t / a) if a > 0 else 1.0
    rel = max(0.0, 1 - max(0.0, t - dur * (1 - r)) / (dur * r)) if r > 0 else 1.0
    return att * rel

def sq(phase, duty=0.5):
    return 1.0 if (phase % 1.0) < duty else -1.0

def tone(f0, f1, dur, vol=0.35, duty=0.5, kind="sq"):
    n = int(SR * dur); out = []; ph = 0.0
    for i in range(n):
        f = f0 + (f1 - f0) * i / n
        ph += f / SR
        v = sq(ph, duty) if kind == "sq" else (2 * abs(2 * (ph % 1) - 1) - 1 if kind == "tri" else random.uniform(-1, 1))
        out.append(v * vol * env(i, n))
    return out

def noise(dur, vol=0.4, lp=0.3):
    n = int(SR * dur); out = []; y = 0.0
    for i in range(n):
        y += lp * (random.uniform(-1, 1) - y)
        out.append(y * vol * 2.5 * env(i, n, 0.002, 0.9))
    return out

def cat(*parts):
    r = []
    for p in parts: r += p
    return r

def mix(a, b):
    n = max(len(a), len(b)); return [(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0) for i in range(n)]

write("audio/sfx/jump.wav", tone(330, 660, 0.12, 0.25, 0.25))
write("audio/sfx/land.wav", noise(0.06, 0.35, 0.15))
write("audio/sfx/death.wav", mix(tone(520, 90, 0.32, 0.3, 0.5), noise(0.25, 0.3, 0.5)))
write("audio/sfx/respawn.wav", cat(tone(392, 392, 0.05, 0.22, 0.25), tone(523, 523, 0.05, 0.22, 0.25), tone(784, 784, 0.08, 0.22, 0.25)))
write("audio/sfx/door.wav", cat(tone(659, 659, 0.09, 0.25, 0.5, "tri"), tone(988, 988, 0.2, 0.25, 0.5, "tri")))
write("audio/sfx/trap.wav", mix(tone(140, 70, 0.18, 0.35, 0.5), noise(0.1, 0.3, 0.6)))
write("audio/sfx/spring.wav", tone(200, 900, 0.22, 0.3, 0.125))
write("audio/sfx/ui_tap.wav", tone(880, 880, 0.03, 0.2, 0.5))
write("audio/sfx/creak.wav", tone(180, 150, 0.15, 0.2, 0.1))

# Music: 32 eighth-note steps (~8.7 s), 110 bpm, C major folk-ish loop (square lead + triangle bass).
bpm = 110; beat = 60 / bpm
notes = {"C4":261.63,"D4":293.66,"E4":329.63,"F4":349.23,"G4":392.0,"A4":440.0,"B4":493.88,"C5":523.25,"D5":587.33,"E5":659.25,"-":0}
lead = "E4 G4 C5 G4 A4 G4 E4 - D4 E4 G4 E4 D4 C4 D4 - E4 G4 C5 D5 E5 D5 C5 A4 G4 A4 G4 E4 D4 - C4 -".split()
bass = ["C3","C3","A2","A2","F2","F2","G2","G2"]
bassf = {"C3":130.81,"A2":110.0,"F2":87.31,"G2":98.0}
step = beat / 2
total = int(SR * step * len(lead))
music = [0.0] * total
for k, nm in enumerate(lead):
    f = notes[nm]
    if not f: continue
    seg = tone(f, f, step * 0.9, 0.12, 0.25)
    s0 = int(SR * step * k)
    for i, v in enumerate(seg):
        if s0 + i < total: music[s0 + i] += v
for bar, nm in enumerate(bass):
    for b in range(4):
        seg = tone(bassf[nm], bassf[nm], beat * 0.8, 0.16, 0.5, "tri")
        s0 = int(SR * (bar * 4 + b) * step)  # 32 bass hits across the 32-step loop
        for i, v in enumerate(seg):
            if s0 + i < total: music[s0 + i] += v
write("audio/music/prototype_loop.wav", music)
print("ok", len(music) / SR, "s music")
