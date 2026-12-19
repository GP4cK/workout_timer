#!/usr/bin/env python3
"""Generate the three cue sounds as 16-bit mono 44.1 kHz WAV files (stdlib only).

Usage: python3 tool/gen_cues.py assets/sounds
"""
import math, struct, sys, wave
from pathlib import Path

RATE = 44100
FADE_S = 0.005  # 5 ms fade in/out avoids clicks


def tone(freq_hz, dur_s, gain=0.9):
    n = int(RATE * dur_s)
    fade = int(RATE * FADE_S)
    out = []
    for i in range(n):
        env = min(1.0, i / fade, (n - 1 - i) / fade)
        # fundamental + a little 2nd harmonic: cuts through music better than a pure sine
        s = math.sin(2 * math.pi * freq_hz * i / RATE) + 0.3 * math.sin(4 * math.pi * freq_hz * i / RATE)
        out.append(gain * env * s / 1.3)
    return out


def silence(dur_s):
    return [0.0] * int(RATE * dur_s)


def write(path, samples):
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))


def main(out_dir):
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    write(out / "tick.wav", tone(1000, 0.12))                       # 3-2-1 countdown
    write(out / "phase_start.wav", tone(1500, 0.45))                # "go": higher, longer
    write(out / "end.wav", tone(1000, 0.2) + silence(0.08)          # rising triple
          + tone(1250, 0.2) + silence(0.08) + tone(1500, 0.6))
    for f in sorted(out.glob("*.wav")):
        print(f, f.stat().st_size, "bytes")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "assets/sounds")
