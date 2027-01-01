"""Synthesises every sound effect and the music of the first chapter."""
import numpy as np, wave, os
SR = 44100; R = np.random.default_rng(3); os.makedirs('assets/audio', exist_ok=True)
def T(s): return np.arange(int(SR * s)) / SR
def filt(x, lo=0, hi=20000, soft=1.0):
    f = np.fft.rfftfreq(len(x), 1 / SR); X = np.fft.rfft(x)
    X *= 1 / np.sqrt(1 + (f / hi) ** (4 * soft)); 
    if lo: X *= 1 / np.sqrt(1 + (lo / np.maximum(f, 1)) ** (4 * soft))
    return np.fft.irfft(X, len(x))
def save(n, x, peak=.8):
    x = np.asarray(x); x = x / max(1e-9, np.abs(x).max()) * peak
    w = wave.open(f'assets/audio/{n}.wav', 'wb'); ch = 1 if x.ndim == 1 else 2
    w.setnchannels(ch); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
def loop(x, s=1.0):
    n = int(SR * s); k = np.linspace(0, 1, n); y = x[:-n].copy(); y[:n] = y[:n] * np.sqrt(k) + x[-n:] * np.sqrt(1 - k); return y
def verb(x, s=1.2, mix=.25, hi=5000):
    n = int(SR * s); ir = filt(R.normal(size=n) * np.exp(-np.arange(n) / SR * 6.9 / s), 150, hi); ir /= np.sqrt((ir ** 2).sum())
    m = len(x) + n; w = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(ir, m), m); return np.concatenate([x, np.zeros(n)]) + w * mix
def modes(s, fs, ds, gs): t = T(s); return sum(g * np.sin(2 * np.pi * f * t + R.random() * 6) * np.exp(-t / d) for f, d, g in zip(fs, ds, gs))
def hit(s, lo, hi, d): return filt(R.normal(size=int(SR * s)), lo, hi) * np.exp(-T(s) / d)
# rain: hiss plus thousands of separate drops
def rain(s, drops, hi):
    x = filt(R.normal(size=int(SR * s)), 500, hi) * .5
    for _ in range(int(drops * s)):
        i = R.integers(0, len(x) - 900); n = R.integers(120, 800); f = R.uniform(900, 6500)
        x[i:i + n] += np.sin(2 * np.pi * f * np.arange(n) / SR) * np.exp(-np.arange(n) / (n / 5)) * R.exponential(.5)
    return x
save('rain', np.stack([loop(rain(13, 420, 7000)), loop(rain(13, 420, 7000))], 1), .5)
gut = loop(filt(rain(9, 60, 1500), 200, 1600)); save('gutter', gut, .5)
# old telephone bell
t = T(1.9); b = sum(g * np.sin(2 * np.pi * f * t) for f, g in ((1050, 1), (1318, .9), (2610, .45), (3270, .4), (5120, .15)))
am = np.where(t < 1.35, .55 + .45 * np.sign(np.sin(2 * np.pi * 21 * t)), 0); am = np.convolve(am, np.exp(-T(.12) / .035) / (SR * .035), 'full')[:len(t)]
save('ring', verb(b * am + hit(1.9, 1500, 7000, 5) * am * .06, 1.0, .2), .6)
save('pickup', verb(np.concatenate([hit(.09, 400, 5000, .012), hit(.25, 200, 3500, .03) * .7]), .4, .2))
save('switch', verb(np.concatenate([hit(.03, 1800, 9000, .004), hit(.12, 900, 6000, .008)]), .3, .15), .5)
for i in range(6): save(f'step{i}', verb(hit(.22, 60, R.uniform(500, 900), .035) + .28 * np.roll(hit(.22, 1200, 5200, .018), 900) + .1 * hit(.22, 2500, 8000, .05), .45, .16), .45)
for i in range(5): save(f'wet{i}', hit(.28, 80, 700, .03) + .7 * np.roll(filt(R.normal(size=int(SR * .28)) * np.exp(-((T(.28) - .06) / .04) ** 2), 1500, 8000), 400), .45)
for i in range(4):
    f = R.uniform(150, 260); save(f'thud{i}', verb(hit(.4, 50, 1400, .04) + modes(.4, [f, f * 2.3, f * 3.9, f * 6.1], [.09, .05, .03, .02], [1, .5, .3, .2]), .6, .25))
def bang(f): return hit(.35, 40, 900, .03) + modes(.35, [f, f * 1.9, f * 3.1], [.1, .06, .03], [1.2, .6, .3])
seq = np.zeros(int(SR * 1.7))
for at, g in ((0, .8), (.3, .9), (.58, 1), (1.02, 1.2)): b = bang(105) * g; i = int(at * SR); seq[i:i + len(b)] += b[:len(seq) - i]
save('broom', verb(seq, .7, .35, 1800))
def creak(s, f0, f1):
    t = T(s); f = np.interp(t, [0, s * .4, s], [f0, f1, f0 * .8]) * (1 + .12 * filt(R.normal(size=len(t)), 0, 14) / .02 * .02)
    p = np.cumsum(f) / SR; x = np.where((p % 1) < .06, 1., 0.) * R.uniform(.5, 1, len(t)); y = sum(filt(x, c * .9, c * 1.12) * g for c, g in ((620, 1), (1130, .8), (1900, .5), (2800, .3)))
    return y * np.sin(np.pi * np.clip(t / s, 0, 1)) ** .5
save('door_open', verb(np.concatenate([hit(.1, 500, 5000, .012) * .5, creak(1.3, 34, 74) / 1.0 * 2]), .8, .3), .55)
save('door_close', verb(np.concatenate([creak(.5, 60, 40), bang(88) * 1.5]), .9, .35), .75)
rat = np.zeros(int(SR * .7))
for at in (0, .11, .2, .36): h = hit(.12, 300, 4200, .014) + modes(.12, [420, 980, 2300], [.03, .02, .01], [.5, .4, .3]); i = int(at * SR); rat[i:i + len(h)] += h
save('locked', verb(rat, .5, .25), .6)
save('dial', hit(.05, 1200, 6500, .005), .45)
save('unlock', verb(np.concatenate([hit(.12, 700, 6000, .01), hit(.1, 300, 3000, .02), modes(.5, [310, 760, 1740], [.12, .07, .04], [1, .5, .3])]), .8, .3), .7)
save('wrong', verb(hit(.25, 200, 1800, .03) + modes(.25, [180, 390], [.05, .03], [1, .4]), .4, .2), .5)
tick = np.zeros(SR * 2); a = hit(.06, 1500, 7000, .004) + modes(.06, [2100, 3400], [.008, .006], [.4, .3]); tick[:len(a)] += a; tick[SR:SR + len(a)] += a * .7; save('tick', tick, .35)
save('chime', verb(modes(4.5, [196, 392.6, 523, 659, 1177, 1764], [2.2, 1.6, 1.1, .8, .4, .25], [1, .7, .35, .3, .2, .12]) + np.pad(hit(.1, 500, 4000, .01), (0, int(SR * 4.5) - int(SR * .1))) * .4, 2.2, .4), .7)
t = T(8); hum = sum(np.sin(2 * np.pi * f * t) * g for f, g in ((50, .5), (100, 1), (150, .3), (200, .4), (300, .16))) + filt(R.normal(size=len(t)), 60, 400) * .5; save('hum', loop(hum), .25)
t = T(7); save('tape_hiss', loop(filt(R.normal(size=len(t)), 900, 9000) + .5 * filt(R.normal(size=len(t)), 30, 120)), .12)
save('tape_click', verb(np.concatenate([hit(.05, 500, 6000, .006), hit(.2, 200, 3000, .015)]), .3, .15), .6)
t = T(3.2); save('sting', verb(filt(sum(np.sin(2 * np.pi * f * t * (1 - .012 * t) + R.random() * 6) for f in (55, 58.3, 82, 87, 233, 247, 1244, 1319)), 0, 2600) * np.exp(-t / 1.1) * (1 - np.exp(-t / .03)), 3, .8), .8)
# music: two bowed, slightly detuned chords breathing over a low drone
def pad(s, notes):
    t = T(s); L = np.zeros(len(t)); Q = L.copy()
    for f in notes:
        for k in range(5):
            d = f * 2 ** (R.normal() * .05 / 12); vib = 1 + .0016 * np.sin(2 * np.pi * R.uniform(.12, .32) * t + R.random() * 6); ph = 2 * np.pi * np.cumsum(d * vib) / SR
            x = sum(np.sin(ph * h + R.random() * 6) / h ** 1.9 for h in range(1, 7)) * (.6 + .4 * np.sin(2 * np.pi * R.uniform(.03, .09) * t + R.random() * 6)); p = R.random(); L += x * (1 - p); Q += x * p
    return np.stack([L, Q], 1)
seg = 16; out = np.zeros((int(SR * (seg * 4 + 4)), 2)); chords = ([55, 110, 130.8, 164.8], [51.9, 103.8, 130.8, 155.6], [43.65, 87.3, 130.8, 207.7], [49, 98, 123.5, 174.6])
for i, c in enumerate(chords):
    x = pad(seg + 4, c); n = len(x); e = np.minimum(1, np.minimum(np.arange(n), n - np.arange(n)) / (SR * 4)) ** 1.3; j = int(i * seg * SR); out[j:j + n] += x * e[:, None]
k = SR * 4; out[:k] += out[-k:]; out = out[:-k]; out = np.stack([filt(out[:, i], 25, 1500) for i in (0, 1)], 1)
for at, f in ((6, 659.3), (13.5, 523.3), (22, 622.3), (31, 415.3), (39, 659.3), (47, 830.6), (55, 493.9)):   # a far, tired piano
    n = modes(5, [f, f * 2.003, f * 3.01, f * 4.02], [1.5, .9, .5, .3], [1, .4, .18, .08]) * (1 - np.exp(-T(5) / .006)); n = verb(n, 3, .9, 3000); i = int(at * SR); m = min(len(n), len(out) - i); out[i:i + m] += (n[:m] * .16 * np.abs(out).max())[:, None] * [.6, .9]
save('music', out, .5)
for i in range(2):
    x = np.zeros(int(SR * 1.3)); b = hit(.25, 900, 12000, .02) * 1.2; x[:len(b)] += b
    for _ in range(38):
        at = int(SR * min(1.0, R.exponential(.16))); f = R.uniform(2200, 8200); n = modes(.25, [f, f * 1.47, f * 2.13], [.05, .03, .015], [1, .6, .3]) * R.uniform(.05, .5); m = min(len(n), len(x) - at); x[at:at + m] += n[:m]
    save(f'shatter{i}', verb(x, .6, .2), .75)
save('heart', np.concatenate([hit(.16, 25, 90, .05) + modes(.16, [48], [.06], [1]), np.zeros(int(SR * .1)), (hit(.2, 25, 80, .05) + modes(.2, [42], [.07], [1])) * .7]), .9)
save('good', verb(modes(1.6, [523.3, 784, 1046.5], [.7, .6, .4], [1, .6, .3]) * (1 - np.exp(-T(1.6) / .01)), 1.6, .5), .5)
