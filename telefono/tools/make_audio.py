"""Sintetiza todos los sonidos del juego (sin muestras de terceros). Uso: python3 tools/make_audio.py"""
import math, random, struct, wave, pathlib
SR = 22050
OUT = pathlib.Path(__file__).parent.parent / "audio"
random.seed(4)

def save(name, s, peak=0.8):
    m = max(1e-6, max(abs(x) for x in s))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(x / m * peak * 32767)) for x in s))

def tone(f0, f1, d, att=0.01, dec=4.0, harm=((1, 1),), noise=0.0):
    n = int(d * SR); ph = 0.0; out = []; lp = 0.0
    for i in range(n):
        t = i / SR; ph += (f0 + (f1 - f0) * t / d) / SR
        e = min(1, t / att) * math.exp(-dec * t / d) * min(1, (d - t) / 0.02)
        lp += 0.15 * (random.uniform(-1, 1) - lp)
        out.append(e * (sum(a * math.sin(2 * math.pi * ph * h) for h, a in harm) + noise * lp * 4))
    return out

def mix(parts):
    out = [0.0] * max(int(o * SR) + len(s) for o, s in parts)
    for o, s in parts:
        k = int(o * SR)
        for i, x in enumerate(s): out[k + i] += x
    return out

BELL = ((1, 1), (2.01, .5), (3.02, .22), (4.2, .1))
note = lambda m: 440 * 2 ** ((m - 69) / 12)

def music(name, chords, bar, drum):
    """Colchón de cuerdas por acorde, melodía de flauta y percusión; se cruza consigo misma para el bucle."""
    total = int(len(chords) * bar * SR); buf = [0.0] * total
    def add(start, s, g):
        k = int(start * SR)
        for i, x in enumerate(s): buf[(k + i) % total] += x * g
    for ci, ch in enumerate(chords):
        n = int(bar * 1.25 * SR)
        for m in ch:
            f = note(m); s = []
            for i in range(n):
                t = i / SR; e = min(1, t / (bar * .3)) * min(1, (bar * 1.25 - t) / (bar * .25))
                v = 0.0
                for det in (-.35, .3):
                    p = (f + det) * t * 2 * math.pi
                    v += math.sin(p) + .35 * math.sin(2 * p) + .15 * math.sin(3 * p)
                s.append(e * v)
            add(ci * bar, s, .1)
        mel = [ch[-1] + 12, ch[1] + 12, ch[2] + 12, ch[1] + 14 if ci % 2 else ch[0] + 12]
        for k, m in enumerate(mel):
            if (ci * 3 + k) % 5 == 4: continue
            f = note(m); d = bar / 4 * 1.5; s = []
            for i in range(int(d * SR)):
                t = i / SR; e = min(1, t / .08) * math.exp(-1.6 * t) * min(1, (d - t) / .05)
                s.append(e * (math.sin(2 * math.pi * f * t + .35 * math.sin(2 * math.pi * 5 * t)) + .1 * random.uniform(-1, 1)))
            add(ci * bar + k * bar / 4, s, .17)
        for k, g in enumerate(drum):
            if g: add(ci * bar + k * bar / len(drum), tone(95, 48, .4, .003, 5, ((1, 1),), .25), g * .5)
    save(name, buf, .7)

if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    save("pop", tone(520, 1100, .11, .003, 4, ((1, 1), (2, .3)), .3), .5)
    save("gate_good", mix([(i * .07, tone(note(m), note(m), .7, .004, 5, BELL)) for i, m in enumerate((69, 73, 76, 81))]))
    save("gate_bad", mix([(0, tone(220, 130, .5, .01, 3, ((1, 1), (1.5, .6), (2.1, .4)), .2)), (.1, tone(155, 90, .6, .01, 3))]))
    save("heal", mix([(i * .11, tone(note(m), note(m), 1.6, .02, 4, BELL)) for i, m in enumerate((62, 69, 74, 78, 81, 86))]))
    save("hurt", tone(170, 70, .28, .002, 4, ((1, 1), (2.3, .4)), .7))
    save("boss", mix([(0, tone(70, 38, 1.8, .05, 2.5, ((1, 1), (1.02, .8), (2.05, .5), (3.1, .3)), .8)), (.15, tone(110, 55, 1.5, .1, 2.5, ((1, 1), (1.41, .7))))]))
    save("orb", tone(300, 90, .5, .03, 3, ((1, 1), (1.5, .5)), .4))
    save("boom", tone(120, 35, .6, .002, 5, ((1, 1),), 1.0))
    save("tap", tone(660, 880, .16, .002, 5, BELL), .6)
    save("win", mix([(o, tone(note(m), note(m), 1.8, .02, 3.5, BELL)) for o, m in ((0, 62), (0, 66), (.2, 69), (.4, 74), (.6, 78), (.8, 81), (1.0, 86), (1.0, 74), (1.0, 69))]))
    save("lost", mix([(o, tone(note(m), note(m), 1.4, .05, 3, ((1, 1), (2, .2)))) for o, m in ((0, 69), (.35, 65), (.7, 62), (1.1, 57))]))
    save("click", tone(700, 500, .07, .002, 4), .4)
    music("calm", [(50, 57, 62, 65), (46, 53, 58, 62), (48, 55, 60, 64), (45, 57, 60, 64)], 4.0, (1, 0, 0, .4, 0, .6, 0, 0))
    music("battle", [(50, 57, 62, 65), (50, 58, 62, 65), (46, 53, 58, 62), (45, 57, 61, 64)], 2.4, (1, .3, .5, 1, .3, .8, .5, .3))
    save("net", mix([(i * .035, tone(420 + i * 130, 900 + i * 160, .3, .01, 3, ((1, 1), (2, .3)), .5)) for i in range(5)]))
    music("galilea", [(55, 62, 67, 71), (52, 59, 64, 67), (48, 55, 60, 64), (50, 57, 62, 66)], 2.7, (1, 0, .5, .3, .8, 0, .5, .3))
