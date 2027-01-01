#!/usr/bin/env python3
"""Plays the 25 songs in songs.txt with a small made-up band and saves them as Ogg.

usage: make-songs.py [name ...]   (needs numpy and ffmpeg)
Every tune is original. A song is written in scale steps, one eighth note per
token: "5" a step, "'" an octave up, "," an octave down, "-" one eighth longer,
"." a rest. Bars are split by "|".
"""
import subprocess, sys, zlib
from functools import lru_cache
from pathlib import Path
import numpy as np

SR = 44100
HERE = Path(__file__).parent
OUT = HERE.parent / "assets/audio/songs"
MAJOR, MINOR = [0, 2, 4, 5, 7, 9, 11], [0, 2, 3, 5, 7, 8, 10]
MODES = {"major": MAJOR, "minor": MINOR, "lydian": [0, 2, 4, 6, 7, 9, 11], "dorian": [0, 2, 3, 5, 7, 9, 10]}


# --- the band ---------------------------------------------------------------
def hz(m): return 440. * 2 ** ((m - 69) / 12)
def secs(d): return np.arange(int(d * SR)) / SR
def noise(n, seed=1): return np.random.default_rng(seed).uniform(-1, 1, n)


def struck(m, parts, d):
    t = secs(d)
    f = hz(m)
    w = sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * k) for r, a, k in parts if f * r < 17000)
    return w * np.minimum(1, t * 900)


def string(m, d, bright=.5, damp=.996):
    """A plucked string: a burst of noise running round a loop that softens it."""
    f = hz(m)
    n = int(SR / f - .5)
    buf = noise(n, int(m * 7))
    k = np.exp(-np.linspace(0, 6, 64) / max(.05, 1.2 - bright))
    buf = np.convolve(np.r_[buf, buf, buf], k / k.sum(), "same")[n:2 * n]
    buf -= buf.mean()
    buf /= np.abs(buf).max() + 1e-9
    rows = [buf]
    for _ in range(int(d * f) + 2):
        prev = rows[-1]
        rows.append(damp * .5 * (prev + np.roll(prev, 1)))
    w = np.concatenate(rows)
    # The loop is a whole number of samples; stretch it to the true pitch.
    at = np.arange(int(d * SR)) * f * (n + .5) / SR
    w = np.interp(at, np.arange(len(w)), w)
    t = secs(d)
    return w * np.minimum(1, t * 700) * np.minimum(1, (d - t) * 25)


def held(m, d, parts, attack=.05, release=.12, vibrato=.0, rate=5.4, detune=(0.,)):
    t = secs(d + release)
    env = np.minimum(1, t / attack) * np.clip((d + release - t) / release, 0, 1)
    out = 0
    for c in detune:
        f = hz(m + c)
        phase = 2 * np.pi * f * t + vibrato * np.sin(2 * np.pi * rate * t) * np.minimum(1, t * 3) * f / rate * .008
        out = out + sum(a * np.sin(phase * r) for r, a in parts if f * r < 16000)
    return out * env / len(detune)


FORMANTS = {"la": (980, 1560, 3300), "lu": (430, 1050, 3000), "na": (900, 1750, 3300), "mm": (330, 1100, 2700)}


def voice(m, d, word="la"):
    """A very small singer: a buzz shaped by the mouth, with a soft l in front."""
    d = max(d, .12)
    t = secs(d + .10)
    f = hz(m)
    glide = 1 - .035 * np.exp(-t * 26)
    wob = 1 + .0062 * np.sin(2 * np.pi * 5.6 * t) * np.clip((t - .16) * 5, 0, 1)
    phase = 2 * np.pi * np.cumsum(f * glide * wob) / SR
    shut, open_ = FORMANTS["mm"], FORMANTS[word]
    k = np.clip(t / .055, 0, 1)[:, None]
    lips = np.array(shut) * (1 - k) + np.array(open_) * k
    out = np.zeros_like(t)
    for h in range(1, 24):
        fh = f * h
        if fh > 9000: break
        gain = sum(g * np.exp(-((fh - lips[:, i]) / (w + .06 * fh)) ** 2) for i, (g, w) in enumerate([(1., 170), (.55, 210), (.22, 380)]))
        out += np.sin(phase * h) * (gain + .10 / h) / h ** .55
    breath = noise(len(t), int(m)) * .012
    env = np.minimum(1, t / .035) * np.clip((d + .10 - t) / .10, 0, 1) * (.86 + .14 * np.exp(-t * 6))
    return (out * .9 + breath) * env


@lru_cache(4096)
def play(kind, m, d):
    """One note. d is how long the key is held, in seconds."""
    if kind == "box": return struck(m, [(1, 1, 3.2), (3, .30, 7), (5.4, .16, 14), (8.9, .05, 26)], 1.9)
    if kind == "glock": return struck(m, [(1, .9, 3.6), (2.76, .34, 8), (5.4, .18, 16)], 1.6)
    if kind == "marimba": return struck(m, [(1, 1, 6.5), (3.93, .26, 18), (9.2, .08, 40)], .9)
    if kind == "vibes": return struck(m, [(1, 1, 1.9), (4, .22, 5), (10, .05, 16)], 2.2) * (1 + .18 * np.sin(2 * np.pi * 5 * secs(2.2)))
    if kind == "celesta": return struck(m, [(1, 1, 2.6), (2, .28, 4), (4, .20, 8), (6, .06, 15)], 2.0)
    if kind == "keys":  # an electric piano with a little bell in it
        t = secs(max(.5, d + .5))
        f = hz(m)
        bell = .9 * np.exp(-t * 5) * np.sin(2 * np.pi * f * 2 * t) + .25 * np.exp(-t * 22) * np.sin(2 * np.pi * f * 14 * t)
        return np.sin(2 * np.pi * f * t + bell) * np.exp(-t * 2.1) * np.minimum(1, t * 500) * np.clip((t[-1] - t) * 6, 0, 1)
    if kind == "uke": return string(m, max(.45, min(d + .25, 1.1)), .45, .990)
    if kind == "harp": return string(m, 2.2, .35, .9975)
    if kind == "koto": return string(m, 1.6, .85, .9955)
    if kind == "pizz": return string(m, .38, .22, .965) * 1.25
    if kind == "flute":
        w = held(m, d, [(1, 1), (2, .20), (3, .07)], .06, .10, .7)
        return w + noise(len(w), int(m)) * .018 * np.minimum(1, secs(len(w) / SR + 1)[:len(w)] * 12) * np.linspace(1, 0, len(w))
    if kind == "whistle": return held(m, d, [(1, 1), (2, .05)], .05, .09, 1.1, 5.9)
    if kind == "clarinet": return held(m, d, [(1, 1), (3, .42), (5, .20), (7, .09), (2, .05)], .04, .08, .25)
    if kind == "squeeze": return held(m, d, [(h, 1 / h ** 1.15) for h in range(1, 11)], .05, .09, .2, 5, (-.07, .07)) * .7
    if kind == "strings": return held(m, d, [(h, 1 / h ** 1.5) for h in range(1, 9)], .22, .35, .35, 5.2, (-.06, 0, .07)) * .8
    if kind == "choir": return sum(voice(m + c, d + .15, "lu") for c in (-.06, .06)) * .45
    if kind == "chip":
        t = secs(d + .05)
        return np.tanh(6 * np.sin(2 * np.pi * hz(m) * t + .15 * np.sin(2 * np.pi * 6 * t))) * .42 * np.exp(-t * 2.2) * np.clip((d + .05 - t) * 40, 0, 1)
    if kind == "tuba": return held(m, min(d, .34), [(1, 1), (2, .55), (3, .28), (4, .12), (5, .05)], .03, .09)
    if kind == "bass":
        t = secs(max(.3, d + .12))
        f = hz(m)
        return (np.sin(2 * np.pi * f * t) + .38 * np.sin(4 * np.pi * f * t) * np.exp(-t * 5) + .14 * np.sin(6 * np.pi * f * t) * np.exp(-t * 9)) * np.exp(-t * 1.9) * np.minimum(1, t * 220) * np.clip((t[-1] - t) * 14, 0, 1)
    if kind in FORMANTS: return voice(m, d, kind)
    raise KeyError(kind)


@lru_cache(64)
def drum(kind):
    t = secs(.5)
    n = noise(len(t), zlib.crc32(kind.encode()))
    air = np.r_[0, np.diff(n)]
    if kind == "kick": return np.sin(2 * np.pi * (48 * t + 5.2 * (1 - np.exp(-t * 32)))) * np.exp(-t * 11) * 1.1
    if kind == "brush": return air * np.exp(-t * 17) * np.minimum(1, t * 120) * .42 + np.sin(2 * np.pi * 185 * t) * np.exp(-t * 30) * .22
    if kind == "clap": return air * (np.exp(-t * 60) + .8 * np.exp(-np.abs(t - .012) * 140) + .9 * np.exp(-np.abs(t - .026) * 42)) * .32
    if kind == "shaker": return np.r_[0, np.diff(air)] * np.exp(-np.abs(t - .022) * 75) * .20
    if kind == "hat": return np.r_[0, np.diff(air)] * np.exp(-t * 62) * .22
    if kind == "jingle": return sum(np.sin(2 * np.pi * f * t) for f in (5210, 6470, 7930, 9120)) * np.exp(-t * 19) * .07 + air * np.exp(-t * 40) * .07
    if kind == "block": return np.sin(2 * np.pi * 940 * t) * np.exp(-t * 52) * .55
    if kind == "low": return np.sin(2 * np.pi * 620 * t) * np.exp(-t * 46) * .55
    if kind == "ting": return sum(a * np.sin(2 * np.pi * f * t) for f, a in ((4150, 1), (6230, .6), (8900, .3))) * np.exp(-t * 7) * .12
    if kind == "drop": return np.sin(2 * np.pi * (700 * t + 900 * t * t)) * np.exp(-t * 26) * .5
    if kind == "steam": return air * np.exp(-t * 30) * np.minimum(1, t * 90) * .26
    raise KeyError(kind)


# --- reading the page --------------------------------------------------------
def step(scale, n):
    return scale[n % 7] + 12 * (n // 7)


def read(line, beats):
    """Notes as [eighth, scale step counted from 0, eighths held]."""
    out, at = [], 0
    bars = [b.split() for b in line.split("|")]
    for i, bar in enumerate(bars):
        used = 0
        for tok in bar:
            long = 1 + tok.count("-")
            if tok[0] != ".":
                out.append([at + used, int(tok[0]) - 1 + 7 * tok.count("'") - 7 * tok.count(","), long])
            used += long
        assert used == beats, f"bar {i + 1} has {used} of {beats}: {' '.join(bar)}"
        at += beats
    return out, len(bars)


def chord(token, scale):
    """Root step and the notes of a chord, in half steps above the key."""
    n = int(token[0]) - 1
    notes = [step(scale, n + k) for k in ((0, 2, 4, 6) if "7" in token[1:] else (0, 2, 4))]
    if "M" in token: notes[1] = notes[0] + 4
    return n, notes


def songs():
    out, now = {}, None
    for raw in (HERE / "songs.txt").read_text().splitlines():
        if not raw.strip() or raw.startswith("#"): continue
        key, _, val = raw.partition(":")
        if key == "song":
            now = val.strip()
            out[now] = {}
        else: out[now][key.strip()] = val.strip()
    return out


# --- how the band keeps time -------------------------------------------------
# chords: what each eighth of the bar plays: b bass, o other bass, c whole chord, 1-4 one note of it
GROOVES = {
    "bounce": ("b.c.o.c.", {"kick": "x...x...", "brush": "..x...x.", "shaker": "xxxxxxxx"}),
    "waltz": ("b.c.c.", {"kick": "x.....", "brush": "..x.x.", "ting": "x....."}),
    "music": ("b2341432", {"ting": "x......."}),
    "music3": ("b23432", {"ting": "x....."}),
    "march": ("b.c.o.c.", {"kick": "x...x...", "brush": "x.xxx.x.", "jingle": "..x...x."}),
    "disco": ("bcocbcoc", {"kick": "x.x.x.x.", "clap": "..x...x.", "hat": ".x.x.x.x"}),
    "bossa": ("b.cbo.c.", {"kick": "x..xx..x", "low": "x..x..x.", "shaker": "xxxxxxxx"}),
    "samba": ("bc.cocc.", {"kick": "x..xx..x", "jingle": "x.xxx.xx", "block": "x.xx.x.x"}),
    "swing": ("b.o.b.oc", {"brush": "..x...x.", "ting": "x.xxx.xx", "kick": "x......."}),
    "tango": ("b..co.c.", {"low": "x..xx.x.", "brush": "......xx"}),
    "strum": ("bccocccc", {"kick": "x...x...", "clap": "..x...x.", "shaker": "xxxxxxxx"}),
    "tick": ("b.1.o.2.", {"block": "x...x...", "low": "..x...x.", "hat": ".x.x.x.x"}),
    "skate": ("b.3.4.", {"jingle": "x.x.x.", "ting": "x....."}),
    "polka": ("b.c.o.cc", {"kick": "x...x...", "clap": "..x...x.", "jingle": ".x.x.x.x"}),
    "train": ("bcbcococ", {"steam": "x.xxx.xx", "kick": "x...x...", "block": "......x."}),
    "pulse": ("b1b2b3b2", {"kick": "x.x.x.x.", "brush": "..x...x.", "hat": "xxxxxxxx"}),
    "drift": ("b234321.", {}),
    "rain": ("b.2.3.4.", {"drop": "x..x.x..", "shaker": "..x...x."}),
}


def perform(name, s):
    scale = MODES[s.get("mode", "major")]
    key = int(s["key"])
    beats = int(s.get("meter", "4")) * 2
    eighth = 30. / float(s["bpm"])
    swing = float(s.get("swing", "0"))
    hand, kit = GROOVES[s["groove"]]
    assert len(hand) == beats, name
    lead, second, comp, low = s["band"].split()
    sparkle = s.get("sparkle", "glock")
    rng = np.random.default_rng(zlib.crc32(name.encode()))
    parts = {}
    for p in "AB":
        notes, bars = read(s[p], beats)
        chords = [c.split("+") for c in s[p + "c"].split()]
        assert len(chords) == bars, f"{name} {p}: {len(chords)} chords for {bars} bars"
        parts[p] = (notes, bars, chords)
    plan = s.get("plan", "i A1 A2 B1 A3 B2 A4 o").split()
    last = {"i": 2, "o": 2}
    total = sum(last[x] if x in last else parts[x[0]][1] for x in plan) * beats * eighth
    mix = np.zeros((2, int((total + 4) * SR)))
    wet = np.zeros_like(mix[0])

    def when(e):
        odd = (e % 2) * swing * eighth
        return e * eighth + odd

    def put(w, at, loud, pan=0., echo=.25):
        i = int(max(0, at + rng.normal(0, .0035)) * SR)
        w = w[:mix.shape[1] - i] * loud * (1 + rng.normal(0, .05))
        mix[0, i:i + len(w)] += w * np.sqrt(.5 - pan * .5)
        mix[1, i:i + len(w)] += w * np.sqrt(.5 + pan * .5)
        wet[i:i + len(w)] += w * echo

    LOUD = {"la": .30, "lu": .30, "na": .30, "mm": .34, "box": .40, "glock": .26, "marimba": .48, "vibes": .36, "celesta": .36, "keys": .34, "uke": .44, "harp": .44,
            "koto": .44, "pizz": .50, "flute": .27, "whistle": .24, "clarinet": .22, "squeeze": .18, "strings": .15, "choir": .15, "chip": .20, "tuba": .27, "bass": .30}

    def sing(kind, m, e, long, loud, pan, echo=.30):
        words = {"la": ("la", "la", "lu", "na")}.get(kind, (kind,))
        put(play(words[int(e) % len(words)], m, round(long * eighth * .94, 3)), when(e), LOUD[kind] * loud, pan, echo)

    at = 0
    for where, sec in enumerate(plan):
        part = "A" if sec in "io" else sec[0]
        notes, bars, chords = parts[part]
        turn = 0 if sec in "io" else int(sec[1])
        if sec in "io": bars = 2
        full = turn >= 2
        for bar in range(bars):
            row = chords[bar if sec != "o" else len(chords) - 2 + bar]
            for e, mark in enumerate(hand):
                root, tones = chord(row[len(row) * e // beats], scale)
                here = at + bar * beats + e
                floor_ = key - (36 if key > 66 else 24)
                if sec == "o" and bar == 1 and e > 0: continue  # the last chord rings
                if mark in "bo":
                    m = floor_ + tones[0 if mark == "b" else 2]
                    while m > floor_ + 9: m -= 12
                    while m < 33: m += 12
                    put(play(low, m, round(eighth * 1.7, 3)), when(here), LOUD[low] * (1 if mark == "b" else .8), 0, .06)
                elif mark == "c":
                    for i, n in enumerate(tones):
                        m = key - 12 + n
                        while m > key + 5: m -= 12
                        put(play(comp, m, round(eighth * .9, 3)), when(here) + i * .009, LOUD[comp] * .32, -.35 + .12 * i, .18)
                elif mark in "1234":
                    k = int(mark) - 1
                    m = key - 12 + (tones + [tones[0] + 12])[min(k, len(tones))]
                    put(play(comp, m, round(eighth * 1.6, 3)), when(here), LOUD[comp] * .62, -.45 + .2 * k, .28)
            # a warm bed under the later rounds
            if full and "pad" in s and sec != "o":
                for c, tok in enumerate(row):
                    for i, n in enumerate(chord(tok, scale)[1][:3]):
                        m = key + n
                        while m > key + 7: m -= 12
                        put(play(s["pad"], m, round(beats * eighth / len(row), 3)), when(at + bar * beats + c * beats // len(row)), LOUD[s["pad"]] * .8, -.5 + .5 * i, .4)
            for kind, hits in kit.items():
                if sec == "i" and kind not in ("shaker", "ting", "block", "drop", "steam", "jingle"): continue
                if sec == "o" and bar == 1: continue
                for e, x in enumerate(hits):
                    if x == "x": put(drum(kind), when(at + bar * beats + e), (.40 if kind != "kick" else .46) * (.9 if turn else .6) * (1 if e % 4 == 0 else .78), {"shaker": .5, "hat": .4, "block": -.5, "low": -.3, "ting": .3, "jingle": .45, "drop": -.2}.get(kind, 0), .10)
            if full and bar == bars - 1 and kit:  # a little roll into the next part
                for k in range(3): put(drum(list(kit)[1 % len(kit)]), when(at + (bar + 1) * beats - 2) + k * eighth * .66, .18 + .05 * k, .1)
        tune = [n for n in notes if n[0] < bars * beats] if sec != "o" else []
        if sec == "i": tune = []
        front = {1: lead, 2: second, 3: lead, 4: lead}.get(turn, lead) if part == "A" else {1: second, 2: lead}.get(turn, second)
        for e, n, long in tune:
            m = key + step(scale, n)
            sing(front, m, at + e, long, 1., .06)
            if turn >= 3 or part == "B" and turn == 2:  # a friend joins in, a third or a sixth below
                row = chords[e // beats]
                tones = [x % 12 for x in chord(row[len(row) * (e % beats) // beats], scale)[1]]
                below = [d for d in (2, 3, 5) if step(scale, n - d) % 12 in tones] or [2]
                sing(second if front != second else lead, key + step(scale, n - below[0]), at + e, long, .50, -.30)
            if turn == 4 and long >= 2: sing(sparkle, m + 12, at + e, long, .55, .45, .5)
        # bells answer wherever the tune takes a breath
        if turn in (2, 3):
            ends = [(x[0], x[0] + x[2]) for x in tune]
            for (a0, _), nxt in zip(ends, [x[0] for x in ends[1:]] + [bars * beats]):
                if nxt - a0 < 4: continue
                row = chords[(nxt - 1) // beats]
                tones = chord(row[-1], scale)[1]
                for k in range(3): sing(sparkle, key + 12 + sorted(tones)[(k + bars) % 3], at + nxt - 2 + k * .5, 1, .42, .5 - .3 * k, .5)
        if sec == "o":
            tones = chord(chords[-1][-1], scale)[1]
            for k, n in enumerate(tones[:3] + [tones[0] + 12, tones[1] + 12, tones[2] + 12, tones[0] + 24]):
                sing(sparkle, key + n, at + beats + k * .5, 2, .6, -.5 + k * .16, .6)
        if sec == "i":
            tones = chord(chords[0][0], scale)[1]
            for k, n in enumerate([tones[0] + 12, tones[1] + 12, tones[2] + 12, tones[0] + 24]): sing(sparkle, key + n, at + 2 * beats - 4 + k, 1, .55, -.3 + k * .2, .5)
        at += bars * beats

    # a small bright room
    n = int(1.5 * SR)
    t = np.arange(n) / SR
    size = 1 << int(np.ceil(np.log2(len(wet) + n)))
    w = np.fft.rfft(wet, size)
    for side in (0, 1):
        ir = noise(n, 11 + side) * np.exp(-t * 4.6) * np.minimum(1, t * 60)
        ir = np.convolve(ir, np.ones(5) / 5, "same") * .055
        mix[side] += np.fft.irfft(w * np.fft.rfft(ir, size), size)[:mix.shape[1]]
    end = int((total + 2.2) * SR)
    mix = mix[:, :end]
    mix[:, -SR:] *= np.linspace(1, 0, SR) ** 2
    mix -= mix.mean(axis=1, keepdims=True)
    loud = np.sqrt(np.mean(mix ** 2))
    return np.tanh(mix * (.125 / loud) * 1.05) * .94


def check(name, s):
    """Strong beats must agree with the chord under them."""
    scale = MODES[s.get("mode", "major")]
    beats = int(s.get("meter", "4")) * 2
    good = all_ = 0
    for p in "AB":
        notes, _ = read(s[p], beats)
        chords = [c.split("+") for c in s[p + "c"].split()]
        for e, n, long in notes:
            if long < 2 and e % beats: continue
            row = chords[e // beats]
            tones = [x % 12 for x in chord(row[len(row) * (e % beats) // beats], scale)[1]]
            m = step(scale, n) % 12
            all_ += 1
            good += m in tones
            if (m - 1) % 12 in tones and m not in tones and long >= 2: print(f"  {name} {p} bar {e // beats + 1}: step {n + 1} rubs")
        assert all(-5 <= n <= 13 for _, n, _ in notes), name
    return good / all_


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    book = songs()
    for name in sys.argv[1:] or book:
        s = book[name]
        fit = check(name, s)
        if "--check" in sys.argv: continue
        w = perform(name, s)
        raw = (w.T * 32000).astype("<i2").tobytes()
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "4", str(OUT / f"{name}.ogg")], input=raw, check=True)
        print(f"{name}: {w.shape[1] / SR:.0f} s, peak {np.abs(w).max():.2f}, {fit:.0%} on the chord")
