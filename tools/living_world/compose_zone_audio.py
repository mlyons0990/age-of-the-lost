"""Original Act 1 loop synthesis. Requires NumPy and FFmpeg with libvorbis."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import argparse
import hashlib
import json
import subprocess

import numpy as np

RATE = 22050
RECIPES = {
    # zone: environmental character, score title, tonic, tempo, score color
    'crownsfall': ('plaza', 'Banners Above the Square', 55, 78, 'harp'),
    'kingsroad_fields': ('field', 'The Missing Mile', 50, 76, 'reed'),
    'bramblewatch': ('wood', 'The Orchard Watch', 52, 67, 'harp'),
    'mossbell_hamlet': ('mill', 'Beneath the Moss Roofs', 57, 74, 'reed'),
    'silverroot_grove': ('wood', 'Leaves That Remember', 48, 64, 'bell'),
    'ashen_tollway': ('ash', 'Ash on the Toll Road', 47, 72, 'strings'),
    'bellwater_mills': ('mill', 'Where the Wheel Turns', 53, 82, 'harp'),
    'highward_steps': ('plaza', 'The Blue Stair', 60, 70, 'bell'),
    'sablemarket_vaults': ('cave', 'Bronze and Buried Names', 44, 66, 'strings'),
    'old_crown_cistern': ('cistern', 'A City Beneath the City', 49, 62, 'bell'),
    'undercroft': ('cave', 'Candles Below', 46, 61, 'strings'),
    'cathedral_of_the_nameless': ('cathedral', 'The Shattered Nave', 45, 58, 'bell'),
    'first_anchor_chamber': ('machine', 'The First Anchor', 43, 73, 'strings'),
    'crownsfall_citadel': ('court', 'The Court at Dusk', 51, 64, 'harp'),
    'whisperwood_forest': ('wood', 'Whisperwood', 54, 69, 'reed'),
    'mossbarrow_crypts': ('cave', 'Moss and Stone', 42, 59, 'bell'),
    'hollowmere': ('marsh', 'The Drowned Crossing', 50, 62, 'reed'),
    'sunken_chapel': ('cistern', 'Beneath the Flooded Arches', 52, 62, 'bell'),
    'greyfen_causeway': ('marsh', 'The Greyfen Road', 49, 74, 'reed'),
    'saltmarrow': ('harbor', 'Mooring Lines', 57, 79, 'harp'),
    'wreckers_strand': ('ocean', 'Beyond the Wrecks', 47, 75, 'strings'),
    'smugglers_grotto': ('sea_cave', 'Water Behind the Wall', 46, 69, 'harp'),
    'lanternfall_cliffs': ('cliff', 'Lanterns Above the Breakers', 53, 68, 'reed'),
    'riftscar_moor': ('rift', 'Scars Across the Moor', 45, 71, 'strings'),
    'oldwatch': ('field', 'A Long Watch', 55, 63, 'reed'),
    'brackwater_ruins': ('marsh', 'The Seal in Brackwater', 48, 66, 'harp'),
    'shattered_observatory': ('machine', 'The Broken Orrery', 51, 71, 'bell'),
    'first_rift': ('rift', 'The Seam Opens', 43, 65, 'strings'),
}

def noise(rng, seconds, frequency):
    count = int(RATE * seconds)
    spectrum = np.fft.rfft(rng.normal(size=count))
    bins = np.fft.rfftfreq(count, 1 / RATE)
    spectrum *= 1 / np.sqrt(1 + (bins / frequency) ** 4)
    spectrum[0] = 0
    return np.fft.irfft(spectrum, n=count) * np.sqrt(RATE / frequency)

def add_at(out, start, event):
    indices = (int(start * RATE) + np.arange(len(event))) % len(out)
    np.add.at(out, indices, event)

def chirp(t, start, end):
    return np.sin(2 * np.pi * (start * t + (end - start) * t * t / (2 * max(t[-1], 0.001))))

def ambient(kind, rng):
    duration = 12
    t = np.arange(RATE * duration) / RATE
    low = noise(rng, duration, 145)
    air = noise(rng, duration, 1300)
    flutter = (0.78 + 0.19 * np.sin(2 * np.pi * t / 6 + rng.uniform(0, 6))
               + 0.12 * np.sin(2 * np.pi * t / 3))
    out = (0.10 * low + 0.016 * air) * flutter
    flybys = None
    if kind in {'wood', 'field', 'marsh', 'ash', 'cliff', 'rift'}:
        out += (0.10 if kind != 'cliff' else 0.23) * air * flutter ** 3
    if kind in {'ocean', 'harbor', 'sea_cave', 'cliff'}:
        # Rounded swells with a brighter, shorter breaker after each rise.
        for i, begin in enumerate((0.7, 4.3, 8.5)):
            width = rng.uniform(0.75, 1.12)
            swell = np.exp(-0.5 * ((t - begin - 1.0) / width) ** 2)
            break_ = np.exp(-0.5 * ((t - begin - 1.36) / 0.32) ** 2)
            out += 0.60 * low * swell + 0.34 * air * break_
        if kind != 'sea_cave':
            flybys = np.zeros((len(out), 2))
            for begin in rng.uniform(1.0, 10.0, 3):
                tt = np.arange(int(RATE * 0.6)) / RATE
                env = np.sin(np.pi * tt / 0.6) ** 1.8
                call = (chirp(tt, 800, 410) + 0.24 * chirp(tt, 1630, 840)) * env
                call *= rng.uniform(0.10, 0.17)
                pan = np.linspace(-0.8, 0.8, len(tt)) * rng.choice([-1, 1])
                add_at(flybys[:, 0], begin, call * np.sqrt((1 - pan) / 2))
                add_at(flybys[:, 1], begin, call * np.sqrt((1 + pan) / 2))
    if kind in {'cave', 'cistern', 'sea_cave', 'cathedral'}:
        out *= 0.31
        for begin in np.sort(rng.uniform(0.25, 11.3, 7 if kind == 'cistern' else 5)):
            tt = np.arange(int(RATE * 0.52)) / RATE
            base = rng.uniform(440, 980)
            impact = (chirp(tt, base * 1.85, base * 0.62) + 0.23 * chirp(tt, base * 2.9, base)) * np.exp(-tt * 13)
            impact *= np.minimum(tt * 550, 1)
            for delay, gain in ((0, .115), (.14, .035), (.31, .016)):
                add_at(out, begin + delay, impact * gain)
    if kind in {'mill', 'plaza', 'court'}:
        out += (0.32 * noise(rng, duration, 540) if kind == 'mill' else 0.18 * noise(rng, duration, 450)) * flutter
        for start in ([1.4, 4.7, 8.6] if kind == 'mill' else [2.5, 8.1]):
            tt = np.arange(int(RATE * .7)) / RATE
            tick = np.sin(2 * np.pi * (145 if kind == 'mill' else 308) * tt) * np.exp(-tt * 13) * np.minimum(tt * 100, 1)
            add_at(out, start + rng.uniform(-.24, .24), tick * .12)
    if kind in {'wood', 'field', 'marsh'}:
        for begin in rng.uniform(0.5, 11.0, 5):
            tt = np.arange(int(RATE * .27)) / RATE
            pitch = rng.uniform(125, 215) if kind == 'marsh' else rng.uniform(1370, 2600)
            sound = chirp(tt, pitch, pitch * 0.78) * np.sin(np.pi * tt / .27) ** 2
            add_at(out, begin, sound * (.07 if kind == 'marsh' else .047))
    if kind in {'rift','machine'}:
        for f, strength in [(72, .06), (162, .04), (234, .025)]:
            out += strength * np.sin(2 * np.pi * f * t + 0.45 * np.sin(2 * np.pi * t / 6)) * flutter
    return out if flybys is None else out[:, None] + flybys

def midi(note): return 440 * 2 ** ((note - 69) / 12)

def voice(v, note, seconds, sustained=False):
    t = np.arange(max(2, int(RATE * seconds))) / RATE
    f = midi(note)
    phase = 2 * np.pi * f * t + 0.22 * np.sin(2 * np.pi * 4.5 * t) * np.minimum(t, 1)
    if sustained:
        env = np.sin(np.pi * t / seconds) ** 0.8
        return (np.sin(phase) + .28 * np.sin(phase * 2.002) + .11 * np.sin(phase * 3.001)) * env
    env = np.minimum(t * 85, 1) * np.exp(-t * (3.2 if v == 'harp' else 2.3))
    env *= np.minimum((seconds - t) * 12, 1)
    if v == 'bell':
        return (np.sin(phase) + .20 * np.sin(phase * 2.005) + .075 * np.sin(phase * 4.08)) * env
    if v == 'reed':
        return (np.sin(phase) + .14 * np.sin(phase * 3) + .10 * np.sin(phase * 2.003)) * env
    return (np.sin(phase) + .35 * np.sin(phase * 2.002) + .12 * np.sin(phase * 3.01)) * env

def score(root, bpm, timbre, rng):
    beat = 60 / bpm
    out = np.zeros(round(RATE * beat * 24))
    scale = [0, 2, 3, 5, 7, 9 if timbre == 'harp' else 8, 10]
    progression = [0, int(rng.choice([2, 3, 5])), int(rng.choice([3, 4, 5])), 0]
    motif = rng.choice([0, 1, 2, 3, 4, 6], 7, replace=True)
    for bar, degree in enumerate(progression):
        downbeat = 6 * bar * beat
        def note(n): return root + scale[n % 7] + 12 * (n // 7)
        chord = [note(degree), note(degree + 2), note(degree + 4)]
        for interval, strength in [(0, .20), (4, .10), (2, .08)]:
            add_at(out, downbeat, voice(timbre, note(degree + interval) - (12 if interval == 0 else 0), 6.22 * beat, True) * strength)
        # Each tune has its own melodic contour, harmony and timbre. Leave space between phrases.
        for i, pulse in enumerate([0, 1.5, 2.5, 4.0, 5.25]):
            if i == 3 and bar in (1, 3): continue
            choice = int(motif[(i + 2 * bar) % len(motif)])
            melody = note(degree + choice) + 12
            if bar == 3 and i == 4: melody = root + 12
            add_at(out, downbeat + pulse * beat, voice(timbre, melody, 1.8 * beat) * rng.uniform(.13, .21))
        for j, semitone in enumerate(chord):
            add_at(out, downbeat + (j + 0.45) * beat, voice('harp', semitone, 3.2 * beat) * .070)
    dry = out.copy()
    for delay, mix in [(0.112, .16), (.231, .11), (.337, .07), (.477, .04)]:
        out += np.roll(dry, int(delay * RATE)) * mix
    return out

def encode(samples, name, rms):
    samples -= samples.mean()
    samples *= rms / max(float(np.sqrt(np.mean(samples * samples))), 1e-6)
    samples = np.clip(samples, -.76, .76)
    fixed = (samples * 32767).astype('<i2')
    subprocess.run(
        ['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(RATE),'-ac',str(1 if fixed.ndim == 1 else fixed.shape[1]),'-i','pipe:0',
         '-map_metadata','-1','-c:a','libvorbis','-q:a','3',str(name)], input=fixed.tobytes(), check=True)
    return {
        'sha256': hashlib.sha256(name.read_bytes()).hexdigest(),
        'seconds': round(len(fixed) / RATE, 3),
        'rms_db': round(20 * np.log10(np.sqrt(np.mean((fixed.astype(float) / 32768) ** 2))), 2),
        'seam_step': round(float(np.max(np.abs(fixed[-1].astype(float) - fixed[0].astype(float)))) / 32768, 5),
    }

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    def make(item):
        zone, (kind, title, root, tempo, timbre) = item
        seed = int.from_bytes(hashlib.sha256(zone.encode()).digest()[:4], 'little')
        rng = np.random.default_rng(seed)
        variants = [('ambience',ambient(kind,rng),.045), ('music',score(root,tempo,timbre,rng),.054)]
        data = {layer:encode(samples,args.output/f'{zone}_{layer}.ogg',rms) for layer,samples,rms in variants}
        return zone, {'environment':kind,'title':title,'root':root,'tempo':tempo,'timbre':timbre,**data}
    with ThreadPoolExecutor(max_workers=3) as pool:
        results = dict(pool.map(make, RECIPES.items()))
    print(json.dumps(results,indent=2))

if __name__ == '__main__':
    main()
