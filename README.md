# Speaker Separation and Noise Removal

A MATLAB project for the Digital Signal Processing course (Al-Nahrain University, Department of AI and Robotics Engineering).

The program takes a recording of several people, removes the background noise, finds who is speaking and when, and gives a separate clean track for each person. Every DSP tool is written from first principles in the `functions` folder, so no MATLAB toolbox is needed.

Two situations are supported:

| Mode | Situation | Microphones | Main method |
| --- | --- | --- | --- |
| 1 | People take turns | 1 | Spectral subtraction + pitch/MFCC speaker identification |
| 2 | People talk at the same time | 3 | Cross-correlation alignment + FastICA + spectral subtraction |

A full description of the theory, the procedure and the solved experiments is in [docs/Lab Sheet - Speaker Separation.pdf](docs/Lab%20Sheet%20-%20Speaker%20Separation.pdf).

## Quick start

1. Open MATLAB and set this folder as the Current Folder.
2. Run `main.m`. It asks a few questions in the Command Window; press ENTER to accept the default value.
3. Pick a source:
   - **Demo**: synthetic voices, no microphone needed. The true speakers are known, so accuracy is measured.
   - **Record**: live recording from the laptop microphone (Mode 1).
   - **Files**: WAV, MP3, M4A, OGG or FLAC files, resampled to 16 kHz.
4. When the run ends, a listening menu lets you play the signal before cleaning, after cleaning, the removed noise and each person alone. Run `listen_results.m` to open it again later.

To reproduce the noise experiment below, run `run_snr_experiment.m`.

## How it works

### Mode 1: turn-taking, one microphone

```
microphone -> band-pass FIR -> spectral subtraction -> VAD -> 1 s chunks
           -> [pitch, MFCC] -> nearest enrolled speaker -> turns -> one track per person
```

| Step | File | Details |
| --- | --- | --- |
| Band-pass filter | `dsp_fir.m`, `dsp_filter.m` | Windowed-sinc, 80 to 4000 Hz, order 512, Hamming window, zero-phase |
| STFT | `dsp_stft.m`, `dsp_istft.m` | N = 512 (32 ms), hop 256, square-root Hann window, exact overlap-add |
| Spectral subtraction | `dsp_denoise.m` | Noise from the 15 % quietest frames, over-subtraction α = 1 to 5 by frame SNR, floor β = 0.02, gain smoothed over 3 bins |
| Voice activity | `dsp_vad.m` | 30 ms frame energy, adaptive threshold, gap filling and minimum length |
| Pitch | `dsp_pitch.m` | Autocorrelation through the FFT, 70 to 400 Hz, voicing threshold 0.45, parabolic interpolation |
| MFCC | `dsp_mfcc.m` | 25 ms frames, 20 Mel filters (80 to 4000 Hz), log, DCT, 13 coefficients |
| Identification | `dsp_enroll.m`, `dsp_identify.m` | 13-value vector (pitch in semitones + MFCC 2 to 13), weighted normalised distance to each enrolled person |

Each person records a short solo sample (about 8 s) first. The program warns when two enrolled voices are less than 2 semitones apart.

### Mode 2: overlapping speech, three microphones

```
mic 1..3 -> band-pass FIR -> alignment on a hand clap (cross-correlation)
         -> FastICA -> spectral subtraction on each source -> naming
```

| Step | File | Details |
| --- | --- | --- |
| Alignment | `dsp_align.m` | Peak of the cross-correlation computed with the FFT, on the first 3 s |
| Separation | `dsp_fastica.m` | Centring, PCA whitening, symmetric FastICA with g = tanh |
| Naming | `run_mode2.m` | Enrollment models (best of the 6 orders) or, without enrollment, sorted by pitch |

Record with three phones at different places, each closer to one person. Start all three, clap once, wait a second, then talk.

## Results

Demo voices, 3 speakers, seed 1. Mode 1 uses mixed noise (white + 50 Hz hum + low rumble); Mode 2 uses white noise. SNR is scale-invariant, so a change of volume is not counted as error.

| Target SNR (dB) | Mode 1 SNR in → out (dB) | Speaker ID (%) | Diarization (%) | Mode 2 best mic → ICA → ICA + denoise (dB) |
| --- | --- | --- | --- | --- |
| 30 | 30.0 → 31.3 | 100 | 100 | 4.6 → 26.1 → 24.5 |
| 20 | 20.1 → 26.6 | 100 | 99.9 | 4.5 → 16.6 → 20.3 |
| 10 | 10.4 → 19.3 | 100 | 93.8 | 4.2 → 7.7 → 13.6 |
| 5 | 6.2 → 15.5 | 100 | 85.1 | 3.6 → 4.4 → 10.1 |
| 0 | 3.0 → 11.7 | 100 | 74.5 | 2.5 → 2.3 → 6.8 |
| −5 | 1.2 → 7.7 | 100 | 71.8 | 1.3 → 0.2 → 0.3 |

![SNR experiment](results/experiment_snr.png)

- Spectral subtraction gains 6.5 to 9.3 dB between 20 and −5 dB input SNR.
- Every detected second of speech is given to the right person. The diarization score falls because the VAD misses quiet speech at low SNR.
- In Mode 2 the best single microphone is limited to about 4.6 dB by the other speakers, even without noise. ICA removes the other speakers and spectral subtraction removes the noise.

The full table is in `results/experiment_snr.csv`.

## Project structure

```
main.m                  interactive entry point
run_snr_experiment.m    performance against noise level (writes results/experiment_snr.*)
listen_results.m        replay the last run
functions/
  run_mode1.m, run_mode2.m     the two pipelines
  dsp_*.m                      DSP building blocks
  demo_voice.m                 source-filter synthetic voices
  plot_*.m, report_*.m, save_*.m, listen_menu.m
  transcribe_whisper.py        optional speech-to-text helper
docs/                   lab sheet (theory, procedure, solved experiments)
results/                output folder
```

Each run writes WAV files (before, after, removed noise, each person), PNG figures and a transcript to `results/`.

## Optional speech-to-text

Speech-to-text is not part of the signal processing and is off by default. When the source is a recording, `main.m` offers two options:

- MATLAB `speech2text` (Audio Toolbox R2022b or newer, English only).
- Whisper running locally through Python (`pip install openai-whisper`, needs `ffmpeg`). This option supports Arabic.

## Limitations

- Speaker identification gets weaker when two people have very similar voices.
- Mode 1 cannot separate people who talk at the same time; that is what Mode 2 is for.
- ICA assumes instant mixing. In a real room, echoes and small delays make the mixing convolutive, so separation is only partial. The demo results are an upper limit.
- Spectral subtraction can leave faint "musical noise", and below 0 dB the cleaning after ICA stops helping.

## Team

Mohammed Nafia Nadhim, Karrar Ahmed Obais, Malak Talaat Sattar, Mustafa Yousif Qasim, Dania Abdulmajeed Muzahim, Mohammed Ali Mohammed Ali, Abdullah Salah Salman.

## License

MIT, see [LICENSE](LICENSE).
