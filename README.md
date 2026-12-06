<p align="center"><img src="docs/logo.svg" alt="speaker separation" width="460"></p>

# Speaker Separation and Noise Removal

A MATLAB program that cleans a noisy recording of several people, finds **who is speaking and when**, and gives a clean track for each person. All DSP tools (FIR filters, STFT, pitch, MFCC, ICA) are written from scratch, so no toolbox is needed.

[![MATLAB](https://img.shields.io/badge/MATLAB-R2016b%2B-0072BD)](https://www.mathworks.com/products/matlab.html)
![Toolboxes](https://img.shields.io/badge/toolboxes-none-77AC30)
[![License](https://img.shields.io/badge/license-MIT-D95319)](LICENSE)
[![Lab sheet](https://img.shields.io/badge/lab%20sheet-PDF-8E44AD)](docs/Lab%20Sheet%20-%20Speaker%20Separation.pdf)
[![Last commit](https://img.shields.io/github/last-commit/mohammadNafia/dsp-speaker-separation)](https://github.com/mohammadNafia/dsp-speaker-separation/commits/main)

Course project, Digital Signal Processing, Al-Nahrain University, Department of AI and Robotics Engineering.

## Two modes

| Mode | When | Mics | How |
| --- | --- | --- | --- |
| 1 | People take turns | 1 | Band-pass filter, spectral subtraction, voice fingerprint (pitch + MFCC) |
| 2 | People talk together | 3 | Align on a hand clap, separate with FastICA, then clean each voice |

## Run it

1. Open MATLAB in this folder.
2. Run `main.m` and answer the questions (ENTER = default).
3. Choose **Demo** to try it without a microphone.

At the end you can listen to the sound before and after cleaning, the removed noise, and each person alone. Run `listen_results.m` to open the last run again, or `run_snr_experiment.m` to repeat the test below.

## Results

Demo voices, 3 speakers:

| Input SNR | Mode 1: after cleaning | Speaker ID | Mode 2: best mic → separated |
| --- | --- | --- | --- |
| 20 dB | 26.6 dB | 100 % | 4.5 → 20.3 dB |
| 10 dB | 19.3 dB | 100 % | 4.2 → 13.6 dB |
| 0 dB | 11.7 dB | 100 % | 2.5 → 6.8 dB |

![SNR experiment](results/experiment_snr.png)

Full numbers are in [results/experiment_snr.csv](results/experiment_snr.csv). The theory, the step-by-step procedure and the solved experiments are in the [lab sheet](docs/Lab%20Sheet%20-%20Speaker%20Separation.pdf).

## Files

```
main.m                 start here
run_snr_experiment.m   performance against noise level
listen_results.m       replay the last run
functions/             DSP tools (dsp_*.m) and the two pipelines (run_mode1.m, run_mode2.m)
docs/                  lab sheet
results/               output folder
```

Speech-to-text is optional and off by default (MATLAB `speech2text`, or Whisper through Python for Arabic).

## Team

Mohammed Nafia Nadhim, Karrar Ahmed Obais, Malak Talaat Sattar, Mustafa Yousif Qasim, Dania Abdulmajeed Muzahim, Mohammed Ali Mohammed Ali, Abdullah Salah Salman.

## License

[MIT](LICENSE)
