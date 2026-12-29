"""Makes the game's sound effects. Run from the project folder: python3 Tools/make_sounds.py"""
import array
import math
import random
import wave

RATE = 44_100


def save(name, samples, peak):
    scale = peak * 32_767 / max(abs(s) for s in samples)
    with wave.open(f"BlackJack/Sounds/{name}.wav", "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(array.array("h", (int(s * scale) for s in samples)).tobytes())


def silence(seconds):
    return [0.0] * int(seconds * RATE)


def add_tone(samples, start, frequency, volume, decay):
    """Adds a note that starts at once and fades out."""
    first = int(start * RATE)
    for i in range(first, len(samples)):
        t = (i - first) / RATE
        samples[i] += volume * min(t / 0.002, 1) * math.exp(-t / decay) * math.sin(2 * math.pi * frequency * t)


def fade_out(samples, seconds=0.02):
    count = int(seconds * RATE)
    for i in range(count):
        samples[-1 - i] *= i / count


def card():
    """A short brush of paper, then a soft tap on the table."""
    noise = random.Random(21)
    samples = silence(0.16)
    low = lower = 0.0
    for i in range(len(samples)):
        t = i / RATE
        low += 0.45 * (noise.uniform(-1, 1) - low)
        lower += 0.08 * (low - lower)
        samples[i] = (low - lower) * math.exp(-(((t - 0.045) / 0.025) ** 2))
    add_tone(samples, 0.07, 170, 0.5, 0.014)
    fade_out(samples)
    save("card", samples, 0.5)


def chip():
    """Two quick clicks of clay chips."""
    samples = silence(0.2)
    for start, volume in ((0, 1), (0.045, 0.6)):
        for frequency, level, decay in ((2_350, 1, 0.014), (3_870, 0.7, 0.010), (5_920, 0.4, 0.006)):
            add_tone(samples, start, frequency, volume * level, decay)
    fade_out(samples)
    save("chip", samples, 0.4)


def win():
    """A rising C major chord."""
    samples = silence(1.1)
    for index, frequency in enumerate((523.25, 659.25, 783.99, 1046.5)):
        for harmonic, level in ((1, 1), (2, 0.3), (3, 0.1)):
            add_tone(samples, index * 0.09, frequency * harmonic, level, 0.22 / harmonic)
    fade_out(samples, 0.1)
    save("win", samples, 0.45)


card()
chip()
win()
