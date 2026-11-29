# Digital Signal Processing
A synthetic measurement contains a 50 Hz target and a 250 Hz interfering tone. How much interference can a short low-pass filter remove while preserving the target?

![Input waveform, filtered waveform and DFT amplitudes](results/filter.png)

## Experiment
Sample one second at 1 kHz. Give the target unit amplitude and the interferer amplitude 0.6. Construct a 41-tap Hamming-windowed sinc filter with a 100 Hz cutoff and normalize its DC gain. The symmetric filter introduces a 20-sample (20 ms) delay.

Compare the input and delay-aligned output to the clean reference. Exclude 20 samples at each end to remove boundary transients. Compute SNR as 10 log10 of reference energy divided by error energy. For the spectrum, use a 1,000-point FFT and one-sided amplitude scaling. Both tones fall exactly on DFT bins. The output spectrum represents periodic steady state.

| Input SNR | Output SNR | Improvement |
|---:|---:|---:|
| 4.44 dB | 49.31 dB | 44.87 dB |

Residual error includes passband gain error and remaining interference. These values describe this deterministic signal.

## Reproduce
Open this folder in MATLAB and run `run_demo`. Base MATLAB suffices. Change the interferer frequency or filter length to explore the cutoff and delay trade-off.

[MATLAB script](run_demo.m) · [Reference measurements](results/metrics.csv)

This example was prepared for the portfolio. The figure and CSV were calculated independently in Python using the same parameters.

## Sampling, DFT and reconstruction
Run `sampling_study` in base MATLAB. It compares a direct 1,024-point DFT with the FFT on five synthetic electrical waveforms sampled at 512, 1,024 and 2,048 Hz. Each record spans 1,024 samples. Bin spacing changes from 0.5 to 1 to 2 Hz. At 512 Hz the 320 Hz tone appears at 192 Hz. Fourier interpolation reconstructs the aliased waveform, even though the DFT and FFT agree.

The script uses MATLAB's timeit for each transform. Basis construction is excluded from the direct DFT timing. Timing depends on the computer. A second experiment compares moving-average, binomial and windowed-sinc filters. The résumé describes targets of 85% noise-power reduction and 8.2 dB SNR improvement. Below, error power includes both residual interference and filter distortion. The numbers in this repository come from new synthetic examples.

[MATLAB sampling study](sampling_study.m) · [15 sampling cases](results/sampling.csv) · [Three-filter comparison](results/filter_comparison.csv)
