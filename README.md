# Simple Audio Effects with MATLAB

A MATLAB script that demonstrates five audio effects on a WAV file: hard-clipping distortion, echo, reverberation, chorus, and vibrato. Each effect plots and returns the processed signal; the demo also plays and saves each result.

## Requirements

- MATLAB
- Signal Processing Toolbox for the `lowpass` function used by reverberation

## Project layout

```text
Simple-Audio-Effects-with-MATLAB/
├── audio_effects.m
├── samples/                 Input WAV files
└── results/
    ├── distorted/           Distortion output
    ├── echo/                Echo output
    ├── reverberated/        Reverberation output
    ├── chorus/              Chorus output
    └── vibrato/             Vibrato output
```

The script expects these folders to exist. The sample WAV files are in `samples/`, and generated files are saved in the corresponding `results/` subfolders.

## Run

1. Open `audio_effects.m` in MATLAB.
2. Set MATLAB's current folder to the project directory.
3. Set `fileName` near the bottom of the script to an input WAV file in `samples/`.
4. Run the script and press a key when prompted to move between effects.

The demo reads the selected audio, displays and plays the original, then applies each effect, plays it, and saves the result using the input filename.

## Effects and demo parameters

The demo uses the following parameters:

| Effect | Parameters | Description |
| --- | --- | --- |
| Distortion | `threshold = 0.15` | Clips samples to the range `[-threshold, threshold]`. |
| Echo | `delay = 500` ms, `echoAmp = 0.5` | Mixes in one scaled copy after the given delay; the output is extended to include it. |
| Reverberation | `nbReflections = 20`, `maxDelay = 1000` ms, `ampDecay = 0.8`, `cutoffDecay = 0.95` | Adds random delayed, progressively quieter and low-pass-filtered reflections. Delays vary between runs. |
| Chorus | `baseDelay = 0.02` s, `delayDepth = 0.005` s, `fm = 1` Hz, `amp = 0.5` | Mixes in a copy with a sinusoidally varying delay. |
| Vibrato | `baseDelay = 0.01` s, `delayDepth = 0.0005` s, `fm = 5` Hz | Replaces samples with a copy at a sinusoidally varying delay, changing pitch over time without mixing in the original as chorus does. |

The effect functions (`distort`, `addEcho`, `reverberate`, `addChorus`, and `addVibrato`) are defined at the top of `audio_effects.m`. Their arguments let you adjust the effect settings when calling them.
