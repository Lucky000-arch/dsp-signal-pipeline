# DSP Signal Processing Pipeline — GNU Octave

A comprehensive, modular digital signal processing (DSP) pipeline built entirely in **GNU Octave**. Covers the full workflow from signal generation/loading through analysis, filtering, performance evaluation, and multi-format export.

## Pipeline Architecture

```
                    ┌──────────────────┐
                    │   INPUT SOURCE   │
                    └────────┬─────────┘
                             │
              ┌──────────────┼──────────────┐
              ↓              ↓              ↓
          Synthetic        WAV            CSV/MAT
              │              │              │
              └──────────────┼──────────────┘
                             ↓
                     PREPROCESSING
                             ↓
                       TIME DOMAIN
                             ↓
                            FFT
                             ↓
                    FREQUENCY ANALYSIS
                             ↓
                       NOISE ANALYSIS
                             ↓
                      FILTER DESIGN
                             ↓
                       FILTER OUTPUT
                             ↓
                 ┌───────────┴───────────┐
                 ↓                       ↓
           FILTERED AUDIO          PERFORMANCE
                 │                  SNR / RMSE
                 ↓                       │
             PLAYBACK                   ↓
                 │                  COMPARISON
                 └───────────┬───────────┘
                             ↓
                         EXPORT
                ┌────────────┼────────────┐
                ↓            ↓            ↓
              WAV          CSV         PNG/PDF
```

## Requirements

- **GNU Octave** ≥ 6.0 ([https://octave.org](https://octave.org))
- **signal** package (auto-installed on first run)

## Quick Start

```octave
% Open Octave, navigate to the project directory, then run:
cd '/path/to/Ms Lab Project'
main_dsp_pipeline
```

A companion Python runner (`scripts/run_dsp_python.py`), compact Octave scripts (`scripts/dsp_pipeline_compact.m`, `scripts/dsp_project_compact.m`), and detailed theory/line-by-line documentation are available under `docs/` (`Code_Explanation.md`, `Code_Explanation_LineByLine.md`, `Detailed_Theory.md`).

The interactive menu will guide you through all operations. For a one-click demo, choose **option [18] Run Full Pipeline**.

## Project Structure

```
Ms Lab Project/
├── main_dsp_pipeline.m          # Main driver with interactive menu
├── README.md                    # This file
│
├── input/                       # Signal input modules
│   ├── generate_synthetic.m     #   9 signal types (sine, chirp, AM/FM, etc.)
│   ├── load_wav.m               #   WAV file loader (stereo → mono)
│   └── load_csv_mat.m           #   CSV/MAT/TXT/DAT loader
│
├── analysis/                    # Analysis modules
│   ├── time_domain_analysis.m   #   Waveform, envelope, histogram, stats
│   ├── fft_analysis.m           #   FFT, magnitude/phase spectrum, PSD
│   ├── frequency_analysis.m     #   Peak detection, harmonics, spectrogram
│   └── noise_analysis.m         #   Noise floor, type ID, band power, SNR est.
│
├── filters/                     # Filter design & application
│   ├── design_filter.m          #   LP/HP/BP/BS/Notch/FIR/IIR design
│   ├── apply_filter.m           #   filter() or filtfilt() application
│   └── filter_response.m        #   Magnitude, phase, group delay, pole-zero
│
├── evaluation/                  # Performance metrics
│   ├── compute_snr.m            #   Signal-to-noise ratio (dB)
│   ├── compute_rmse.m           #   RMSE and normalized RMSE
│   └── compare_signals.m        #   Side-by-side comparison plots
│
├── output/                      # Export modules
│   ├── export_wav.m             #   Export as WAV audio file
│   ├── export_csv.m             #   Export data as CSV with headers
│   └── export_plots.m           #   Export figures as PNG (300 DPI) / PDF
│
├── utils/                       # Utilities
│   ├── setup_packages.m         #   Package installer & loader
│   └── plot_helpers.m           #   Consistent plot styling
│
├── data/                        # Place input files here
│   └── (your WAV/CSV/MAT files)
│
└── results/                     # Output directory (auto-created)
    ├── filtered/                #   Exported WAV files
    ├── plots/                   #   Exported PNG/PDF figures
    └── data/                    #   Exported CSV data
```

## Features

### Input Sources
| Source | Function | Formats |
|--------|----------|---------|
| Synthetic | `generate_synthetic()` | 9 types: sine, square, triangle, sawtooth, white noise, pink noise, chirp, AM, FM |
| Audio File | `load_wav()` | WAV, FLAC, OGG (via libsndfile) |
| Data File | `load_csv_mat()` | CSV, TXT, DAT, MAT |

### Signal Analysis
| Module | Key Outputs |
|--------|-------------|
| Time Domain | Waveform, envelope (Hilbert), histogram, RMS, crest factor, zero-crossings |
| FFT | Single-sided magnitude spectrum (dB), phase spectrum, PSD |
| Frequency | Peak detection, fundamental frequency, harmonics, -3dB bandwidth, spectrogram |
| Noise | Noise floor, noise type (white/pink/brown), band power, SNR estimate, Gaussianity test |

### Filter Design
| Type | Methods Available |
|------|-------------------|
| Low-pass | Butterworth, Chebyshev I/II, Elliptic, FIR Windowed |
| High-pass | Butterworth, Chebyshev I/II, Elliptic, FIR Windowed |
| Band-pass | Butterworth, Chebyshev I/II, Elliptic, FIR Windowed |
| Band-stop | Butterworth, Chebyshev I/II, Elliptic, FIR Windowed |
| Notch | `pei_tseng_notch()` — allpass-based IIR |
| Custom FIR | `fir2()` — arbitrary frequency response |
| Custom IIR | Direct coefficient specification |

### Performance Metrics
- **SNR** — Signal-to-Noise Ratio (dB), with before/after improvement
- **RMSE** — Root Mean Squared Error (absolute and normalized)
- **Correlation** — Pearson correlation between clean and filtered signals
- **Visual comparison** — 6-panel side-by-side plots

### Export
- **WAV** — Normalized audio files
- **CSV** — Time-stamped data with headers
- **PNG** — 300 DPI raster plots
- **PDF** — Vector graphics plots

## Usage Examples

### Manual Step-by-Step
```octave
% 1. Generate a 440 Hz sine wave with noise
[sig, t, fs] = generate_synthetic('sine', 44100, 1.0, 440);

% 2. Analyze in time domain
stats = time_domain_analysis(sig, fs, 1);

% 3. FFT analysis
[f, mag, ph] = fft_analysis(sig, fs, 2);

% 4. Design a low-pass Butterworth filter at 1000 Hz
params.fc = 1000; params.order = 4;
[b, a] = design_filter('lowpass', 'butterworth', fs, params);

% 5. Apply filter
filtered = apply_filter(b, a, sig, 'filtfilt');

% 6. Export
export_wav(filtered, fs, 'results/filtered/output.wav');
```

### Automated Full Pipeline
```octave
main_dsp_pipeline
% Then select option [18] for the automated demo
```

## Input File Formats

### CSV Files
Place in the `data/` folder. Accepted formats:
```
% Single column (amplitude only, sample rate prompted):
0.000
0.123
0.245
...

% Two columns (time, amplitude):
0.000000, 0.000
0.000023, 0.123
0.000045, 0.245
...
```

### MAT Files
Variables are auto-detected. Recognized names:
- Signal: `signal`, `data`, `x`, `y`, `sig`
- Sample rate: `fs`, `Fs`, `sample_rate`, `sr`

## License

This project is for academic / lab use.
