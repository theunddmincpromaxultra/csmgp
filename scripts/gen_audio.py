#!/usr/bin/env python3
"""Generates a short procedurally-synthesised "epic" CS2-vibe loop.

We deliberately do NOT use anything copyrighted. The output is a
twelve-second 16-bit stereo WAV file that seamlessly loops:
 - dark drone pad in C minor (deep saw + sub-bass)
 - tense ostinato pattern triggered every two beats
 - tactical hi-hat ticks on the off-beat
 - light reverb-ish exponential tail

Output: resources/audio/theme_loop.wav (~2 MB).
Run this script once; the resulting file is committed to the repo.
"""
from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

import numpy as np

OUT = Path(__file__).resolve().parent.parent / "resources" / "audio" / "theme_loop.wav"
OUT.parent.mkdir(parents=True, exist_ok=True)

SR = 44_100
DURATION = 12.0          # seconds — seamless loop
BPM = 92
BEAT = 60.0 / BPM
NUM_SAMPLES = int(SR * DURATION)

t = np.arange(NUM_SAMPLES) / SR


# --- Helpers -----------------------------------------------------------------

def saw(freq: float, mod: np.ndarray | float = 0.0) -> np.ndarray:
    phase = (freq * t + mod) % 1.0
    return 2.0 * phase - 1.0


def sine(freq: float, phase: float = 0.0) -> np.ndarray:
    return np.sin(2 * math.pi * freq * t + phase)


def env_pluck(start: float, attack: float, decay: float) -> np.ndarray:
    """Exponential pluck envelope starting at `start` seconds."""
    out = np.zeros_like(t)
    idx = np.arange(NUM_SAMPLES) - int(start * SR)
    valid = idx >= 0
    a = int(attack * SR)
    d = int(decay * SR)
    # Attack ramp.
    out[valid & (idx < a)] = idx[valid & (idx < a)] / max(a, 1)
    # Exponential decay tail.
    mask = valid & (idx >= a) & (idx < a + d)
    out[mask] = np.exp(-3.0 * (idx[mask] - a) / max(d, 1))
    return out


# --- Layer 1: dark drone pad (C minor: C2, Eb3, G3) --------------------------

pad = np.zeros_like(t)
for freq in (65.41, 155.56, 196.00):    # C2, Eb3, G3
    pad += 0.18 * saw(freq, mod=0.001 * sine(0.2))
# Sub-bass on root.
pad += 0.32 * sine(32.7)                # C1
# Slow swell.
pad *= 0.5 + 0.5 * np.sin(2 * math.pi * (1.0 / DURATION) * t)


# --- Layer 2: tense ostinato pattern -----------------------------------------

# Notes: C4, G4, Bb4, Eb5 played as plucked saw stabs on each beat.
notes = [261.63, 392.00, 466.16, 622.25, 466.16, 392.00, 311.13, 261.63,
         261.63, 392.00, 466.16, 622.25, 466.16, 392.00, 311.13, 233.08]
# Spread one note per half-beat for a driving feel.
osti = np.zeros_like(t)
step = BEAT / 2.0
for i, freq in enumerate(notes):
    start = i * step
    if start >= DURATION:
        break
    env = env_pluck(start, attack=0.005, decay=0.32)
    osti += 0.25 * env * saw(freq)


# --- Layer 3: tactical hi-hat ticks on every off-beat ------------------------

hat = np.zeros_like(t)
for i in range(int(DURATION / step)):
    if i % 2 == 0:
        continue
    start = i * step + step * 0.5
    if start >= DURATION:
        break
    env = env_pluck(start, attack=0.0, decay=0.08)
    # White noise tick band-limited by an env.
    seg = np.random.default_rng(seed=42 + i).normal(0.0, 1.0, NUM_SAMPLES)
    hat += 0.06 * env * seg


# --- Mix and apply a gentle "epic" low-shelf swell ---------------------------

mix = pad + osti + hat

# Smooth low-pass to round off harshness from saw layers.
b = 0.06
filtered = np.empty_like(mix)
prev = 0.0
for i, sample in enumerate(mix):
    prev = prev + b * (sample - prev)
    filtered[i] = prev
mix = 0.6 * mix + 0.4 * filtered

# Final limiter — normalise to -3 dBFS.
peak = float(np.max(np.abs(mix)))
if peak > 0:
    mix = mix / peak * 0.7

# Crossfade the head and tail (~100 ms) so the loop is seamless.
xfade = int(0.10 * SR)
window = np.linspace(0.0, 1.0, xfade)
head = mix[:xfade].copy()
tail = mix[-xfade:].copy()
mix[:xfade] = head * window + tail * (1.0 - window)
mix = mix[:NUM_SAMPLES - xfade]


# --- Write 16-bit stereo WAV -------------------------------------------------

samples = (mix * 32767.0).astype(np.int16)
stereo = np.column_stack([samples, samples]).reshape(-1)

with wave.open(str(OUT), "wb") as w:
    w.setnchannels(2)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(struct.pack(f"<{len(stereo)}h", *stereo))

print(f"Wrote {OUT} ({OUT.stat().st_size // 1024} KB, "
      f"{(len(samples) / SR):.1f}s)")
