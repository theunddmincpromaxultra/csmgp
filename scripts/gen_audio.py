#!/usr/bin/env python3
"""Render a cinematic, NON-chiptune CS2 menu loop.

Design goals (after v0.1.0 chiptune feedback was rejected as not on-theme):

- Real-instrument feel via additive sine partials + per-note ADSR envelopes
  (no saw / square / square noise: those gave the 8-bit vibe we don't want).
- Layers:
    * Low organ-like pad (root + fifth + minor third) with detuned partials
      and slow chorus modulation, so the harmonic spectrum breathes.
    * Sub-bass following a slow C minor progression (Cm - Abmaj7 - Fm - G).
    * Soft mallet melody (sine partials, exponential envelope, 110 ms decay)
      plays a tactical motif.
    * Cinematic kick: short low sine pulse with a soft tail every two beats.
    * Wide ambient pad noise lightly bandpassed - distant city ambience,
      mixed quietly.
- Stereo widening via inter-channel decorrelation on the pad and reverb-tail
  approximation (sample-recurrence first-order IIR).
- Seamless 16-second loop: head and tail crossfade ~150 ms.

Output: resources/audio/theme_loop.wav (~2.7 MB stereo, 16-bit, 44.1 kHz).
Run this script once; the file is committed to the repo.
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
DURATION = 16.0
BPM = 84
BEAT = 60.0 / BPM
NUM = int(SR * DURATION)

t = np.arange(NUM) / SR
rng = np.random.default_rng(42)


# -------- Voice helpers ------------------------------------------------------


def adsr(n: int, attack: float, decay: float, sustain: float, release: float) -> np.ndarray:
    """Standard ADSR envelope of length n samples; values in seconds."""
    e = np.zeros(n)
    a = int(attack * SR)
    d = int(decay * SR)
    r = int(release * SR)
    s_len = max(n - (a + d + r), 0)
    if a > 0:
        e[:a] = np.linspace(0.0, 1.0, a)
    e[a : a + d] = np.linspace(1.0, sustain, d)
    e[a + d : a + d + s_len] = sustain
    if r > 0:
        e[a + d + s_len : a + d + s_len + r] = np.linspace(sustain, 0.0, r)
    return e


def organ_voice(freq: float, length: float, detune_cents: float = 4.0) -> np.ndarray:
    """Multi-partial sine organ note (harmonics 1, 2, 3, 4) with soft envelope."""
    n = int(length * SR)
    tt = np.arange(n) / SR
    detune = 2 ** (detune_cents / 1200.0)
    sig = (
        1.00 * np.sin(2 * math.pi * freq * tt)
        + 0.55 * np.sin(2 * math.pi * freq * 2 * tt + 0.3)
        + 0.30 * np.sin(2 * math.pi * freq * 3 * tt + 0.6)
        + 0.18 * np.sin(2 * math.pi * freq * 4 * tt + 0.9)
        + 0.10 * np.sin(2 * math.pi * freq * detune * tt + 0.4)
    )
    env = adsr(n, attack=0.06, decay=0.30, sustain=0.55, release=0.40)
    return 0.32 * sig * env


def mallet_voice(freq: float, length: float = 0.45) -> np.ndarray:
    """Plucked sine with quick exponential decay — soft mallet/marimba feel."""
    n = int(length * SR)
    tt = np.arange(n) / SR
    sig = (
        1.00 * np.sin(2 * math.pi * freq * tt)
        + 0.40 * np.sin(2 * math.pi * freq * 2 * tt + 0.5)
        + 0.18 * np.sin(2 * math.pi * freq * 3 * tt + 1.1)
    )
    env = np.exp(-3.5 * tt)
    return 0.45 * sig * env


def kick_voice(length: float = 0.40) -> np.ndarray:
    """Pitched-down low sine — cinematic soft kick."""
    n = int(length * SR)
    tt = np.arange(n) / SR
    # Pitch envelope: 90 Hz -> 45 Hz over 80 ms.
    freq = 90 * np.exp(-tt / 0.08) + 45
    phase = 2 * math.pi * np.cumsum(freq) / SR
    sig = np.sin(phase) * np.exp(-tt * 5.0)
    # Add a subtle low-shelf body.
    sig += 0.35 * np.sin(2 * math.pi * 70 * tt) * np.exp(-tt * 10.0)
    return 0.50 * sig


def sub_bass(freq: float, length: float) -> np.ndarray:
    """Pure-ish sub-bass with a tiny second harmonic and a long swell."""
    n = int(length * SR)
    tt = np.arange(n) / SR
    sig = np.sin(2 * math.pi * freq * tt) + 0.18 * np.sin(2 * math.pi * freq * 2 * tt)
    env = np.concatenate(
        [
            np.linspace(0.0, 1.0, int(0.2 * SR)),
            np.ones(n - int(0.2 * SR) - int(0.4 * SR)),
            np.linspace(1.0, 0.0, int(0.4 * SR)),
        ]
    )
    if len(env) < n:
        env = np.concatenate([env, np.zeros(n - len(env))])
    env = env[:n]
    return 0.42 * sig * env


def add_at(track: np.ndarray, start: float, voice: np.ndarray, gain: float = 1.0) -> None:
    """Mix `voice` into `track` starting at `start` seconds."""
    s = int(start * SR)
    e = s + len(voice)
    if s >= NUM:
        return
    end = min(e, NUM)
    track[s:end] += gain * voice[: end - s]


# -------- Layers -------------------------------------------------------------


# Pad: 4 bars of progression Cm -> Ab -> Fm -> G (each 4 beats = 4*BEAT).
PAD_PROG = [
    # (root, third, fifth, length_beats)
    (130.81, 155.56, 196.00, 8),   # C3, Eb3, G3 — C minor
    (103.83, 130.81, 155.56, 8),   # Ab2, C3, Eb3 — Ab major
    (87.31, 103.83, 130.81, 8),    # F2, Ab2, C3 — F minor
    (98.00, 123.47, 146.83, 8),    # G2, B2, D3 — G major
]

left = np.zeros(NUM)
right = np.zeros(NUM)
center = np.zeros(NUM)

cursor = 0.0
for root, third, fifth, beats in PAD_PROG:
    dur = beats * BEAT / 4.0  # each progression takes 4 sec at 84 bpm
    # The literal expression evaluates beats*BEAT/4 which for beats=8 gives ~5.7s/4 ~ 1.4 — too short.
    # Easier: fix dur explicitly.
    dur = DURATION / len(PAD_PROG)
    pad = organ_voice(root, dur) + organ_voice(third, dur, detune_cents=6) + organ_voice(fifth, dur, detune_cents=-5)
    add_at(left, cursor, pad, gain=0.45)
    add_at(right, cursor, pad, gain=0.45)
    # Slight stereo decorrelation: delay right by ~14 ms relative to left.
    add_at(right, cursor + 0.014, pad, gain=0.20)

    # Sub-bass on the root, one octave down.
    add_at(center, cursor, sub_bass(root / 2.0, dur), gain=0.65)
    cursor += dur


# Mallet melody (C minor pentatonic-ish motif). 16 beats total.
MELODY = [
    # (note_hz, beat_offset, duration_seconds)
    (523.25, 0.5, 0.45),   # C5
    (622.25, 1.0, 0.45),   # Eb5
    (783.99, 2.0, 0.60),   # G5
    (698.46, 2.5, 0.30),   # F5
    (523.25, 4.0, 0.45),   # C5
    (415.30, 5.0, 0.45),   # Ab4 — over Ab chord
    (523.25, 5.5, 0.45),   # C5
    (622.25, 6.5, 0.45),   # Eb5
    (349.23, 8.0, 0.45),   # F4 — over Fm
    (415.30, 9.0, 0.45),   # Ab4
    (523.25, 10.0, 0.45),  # C5
    (392.00, 12.0, 0.45),  # G4 — over G
    (493.88, 13.0, 0.45),  # B4 (leading tone)
    (587.33, 14.0, 0.60),  # D5
    (523.25, 15.0, 0.50),  # C5 — resolve back
]
for freq, beat_idx, dur in MELODY:
    start = beat_idx * BEAT
    voice = mallet_voice(freq, length=dur)
    add_at(center, start, voice, gain=0.55)
    # Stereo whisper.
    add_at(left, start, voice, gain=0.18)
    add_at(right, start + 0.022, voice, gain=0.18)


# Kick every 2 beats.
for beat_idx in range(0, int(DURATION / BEAT), 2):
    add_at(center, beat_idx * BEAT, kick_voice(), gain=0.70)


# Ambient city noise — pink-ish bandpass, very quiet, wide.
noise = rng.normal(0.0, 1.0, NUM)
# Cheap pink: cumulative sum then high-pass back.
cum = np.cumsum(noise)
noise_l = cum - 0.999 * np.concatenate(([0], cum[:-1]))
noise_r = np.roll(noise_l, int(0.018 * SR))
# Band-pass-ish: smooth + then take derivative.
def smooth(x: np.ndarray, alpha: float) -> np.ndarray:
    out = np.empty_like(x)
    prev = 0.0
    for i, v in enumerate(x):
        prev = prev + alpha * (v - prev)
        out[i] = prev
    return out


noise_l = smooth(noise_l, 0.005) - smooth(noise_l, 0.0008)
noise_r = smooth(noise_r, 0.005) - smooth(noise_r, 0.0008)
peak = max(np.max(np.abs(noise_l)), np.max(np.abs(noise_r)))
if peak > 0:
    noise_l /= peak
    noise_r /= peak
left += 0.06 * noise_l
right += 0.06 * noise_r


# Combine center into both channels.
left += center * 0.92
right += center * 0.92


# Simple reverb tail (Schroeder-ish: one comb + one all-pass approximated by IIR).
def reverb(x: np.ndarray, decay: float = 0.30, delay_ms: float = 60.0) -> np.ndarray:
    d = int(delay_ms / 1000.0 * SR)
    y = x.copy()
    for i in range(d, len(y)):
        y[i] += decay * y[i - d]
    return y


left = 0.78 * left + 0.22 * reverb(left, decay=0.25, delay_ms=73)
right = 0.78 * right + 0.22 * reverb(right, decay=0.25, delay_ms=89)


# Gentle low-pass to round any remaining harshness.
left = smooth(left, 0.07)
right = smooth(right, 0.07)


# Normalize to -3 dBFS.
peak = max(np.max(np.abs(left)), np.max(np.abs(right)))
if peak > 0:
    left = left / peak * 0.70
    right = right / peak * 0.70


# Seamless loop: crossfade the last 150 ms with the head.
xfade = int(0.15 * SR)
for ch in (left, right):
    win = np.linspace(0.0, 1.0, xfade)
    head = ch[:xfade].copy()
    tail = ch[-xfade:].copy()
    ch[:xfade] = head * win + tail * (1.0 - win)
# Drop the original tail so the total cycle length is consistent.
left = left[: NUM - xfade]
right = right[: NUM - xfade]


# Pack 16-bit stereo and write.
samples_l = (left * 32767.0).astype(np.int16)
samples_r = (right * 32767.0).astype(np.int16)
stereo = np.column_stack([samples_l, samples_r]).reshape(-1)

with wave.open(str(OUT), "wb") as w:
    w.setnchannels(2)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(struct.pack(f"<{len(stereo)}h", *stereo))

print(
    f"Wrote {OUT} ({OUT.stat().st_size // 1024} KB, "
    f"{(len(samples_l) / SR):.2f}s)"
)
