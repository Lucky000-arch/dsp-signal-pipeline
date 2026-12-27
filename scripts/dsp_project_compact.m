% ========================================================================
%  DIGITAL SIGNAL PROCESSING (DSP) PIPELINE - MINI PROJECT
%  ========================================================================
%  Description: This script demonstrates a complete end-to-end DSP workflow.
%  It generates a multi-tone signal, corrupts it with noise, analyzes its
%  frequency spectrum, designs a Butterworth filter, applies it, and
%  evaluates the performance (SNR, RMSE) with comprehensive visualizations.
%
%  Course  : MS Lab Project
%  Date    : September 2026
%  ========================================================================

% --- Initialization ---
clc;            % Clear the command window
close all;      % Close any open figures
clear;          % Clear all workspace variables
pkg load signal;% Load the signal processing toolbox (required for DSP functions)

fprintf('\n========== STARTING DSP PIPELINE ==========\n\n');

%% =====================================================================
%  STEP 1: GENERATE INPUT SIGNAL & NOISE
%  =====================================================================
%  We create a clean test signal with multiple frequency components,
%  then corrupt it with Additive White Gaussian Noise (AWGN).
%  =====================================================================

fs       = 8000;                              % Sampling frequency in Hz
duration = 1.0;                               % Signal duration in seconds
t        = (0 : 1/fs : duration - 1/fs)';     % Time vector (column vector)
N        = length(t);                         % Total number of samples

% --- Runtime User Input ---
fprintf('Do you want to enter custom frequencies? (y/n)\n');
use_custom = input('Choice [default: n]: ', 's');

if strcmpi(use_custom, 'y')
    f1 = input('Enter first frequency (Hz)  [e.g., 200] : ');
    f2 = input('Enter second frequency (Hz) [e.g., 600] : ');
    f3 = input('Enter noise frequency (Hz)  [e.g., 2500]: ');
else
    f1 = 200;  % Low frequency fundamental (Hz)
    f2 = 600;  % Mid frequency harmonic (Hz)
    f3 = 2500; % High frequency noise component (Hz)
end

% Construct the clean composite signal
clean_signal = sin(2*pi*f1*t)      ...        % Base tone
             + 0.6*sin(2*pi*f2*t)  ...        % Harmonic tone (60% amplitude)
             + 0.3*sin(2*pi*f3*t);            % Noise tone (30% amplitude)

% Add white Gaussian noise to achieve a specific Signal-to-Noise Ratio (SNR)
target_snr_dB = 10;                           % Desired SNR in decibels
sig_power     = mean(clean_signal.^2);        % Average power of clean signal
noise_power   = sig_power / (10^(target_snr_dB/10)); % Calculate required noise power
noise         = sqrt(noise_power) * randn(N, 1);     % Generate AWGN
noisy_signal  = clean_signal + noise;         % Combine signal and noise

fprintf('[OK] Step 1: Signal Generated (200Hz + 600Hz + 2500Hz, %d dB SNR)\n', target_snr_dB);

%% =====================================================================
%  STEP 2: TIME DOMAIN ANALYSIS
%  =====================================================================
%  Calculate basic time-domain statistics of the noisy signal.
%  =====================================================================

rms_val  = sqrt(mean(noisy_signal.^2));       % Root Mean Square value
peak_val = max(abs(noisy_signal));            % Peak absolute amplitude
crest_factor = peak_val / rms_val;            % Crest factor (Peak to RMS ratio)

fprintf('[OK] Step 2: Time Domain Stats -> RMS: %.3f, Peak: %.3f, Crest: %.3f\n', ...
        rms_val, peak_val, crest_factor);

%% =====================================================================
%  STEP 3: FAST FOURIER TRANSFORM (FFT) ANALYSIS
%  =====================================================================
%  Convert the signal to the frequency domain to observe its spectrum.
%  =====================================================================

NFFT    = 2^nextpow2(N);                      % Zero-pad to next power of 2 for fast FFT
X       = fft(noisy_signal, NFFT);            % Compute FFT
X_mag   = abs(X(1:NFFT/2+1)) / N;             % Extract single-sided magnitude
X_mag(2:end-1) = 2 * X_mag(2:end-1);          % Scale to conserve energy
X_dB    = 20 * log10(X_mag + eps);            % Convert magnitude to dB
f_axis  = (0:NFFT/2) * fs / NFFT;             % Create frequency axis in Hz

fprintf('[OK] Step 3: FFT Computed (%d points)\n', NFFT);

%% =====================================================================
%  STEP 4: FILTER DESIGN & APPLICATION
%  =====================================================================
%  Design a 6th-order Butterworth Low-Pass Filter (LPF) to remove the
%  high-frequency noise and the 2500 Hz signal component.
%  =====================================================================

filter_order = 6;                             % 6th order for steep roll-off
fc           = 1000;                          % Cutoff frequency at 1000 Hz
Wn           = fc / (fs/2);                   % Normalize frequency to Nyquist (0 to 1)

% Design the filter (returns numerator 'b' and denominator 'a' coefficients)
[b, a] = butter(filter_order, Wn, 'low');

% Apply filter using filtfilt for zero-phase distortion (forward & backward filtering)
filtered_signal = filtfilt(b, a, noisy_signal);

% Compute the theoretical frequency response of our designed filter
[H, w_response] = freqz(b, a, 1024, fs);

fprintf('[OK] Step 4: %dth-Order LPF Designed (fc=%d Hz) and Applied\n', filter_order, fc);

%% =====================================================================
%  STEP 5: EVALUATION (SNR & RMSE)
%  =====================================================================
%  Quantify the improvement by comparing SNR and RMSE before/after.
%  =====================================================================

% SNR Before Filtering
noise_before = noisy_signal - clean_signal;
snr_before   = 10 * log10(mean(clean_signal.^2) / mean(noise_before.^2));

% SNR After Filtering
noise_after  = filtered_signal - clean_signal;
snr_after    = 10 * log10(mean(clean_signal.^2) / mean(noise_after.^2));

% Root Mean Squared Error (RMSE)
rmse_val = sqrt(mean(noise_after.^2));

fprintf('[OK] Step 5: Evaluation Complete\n');
fprintf('     -> SNR Before : %5.2f dB\n', snr_before);
fprintf('     -> SNR After  : %5.2f dB (Improvement: %.2f dB)\n', snr_after, snr_after-snr_before);
fprintf('     -> RMSE After : %5.4f\n', rmse_val);

%% =====================================================================
%  STEP 6: COMPREHENSIVE VISUALIZATION
%  =====================================================================
%  Generate a 4-panel figure summarizing the entire pipeline.
%  =====================================================================

fig = figure(1, 'position', [100, 100, 1000, 700], 'name', 'DSP Pipeline Results');

% Panel 1: Time Domain (Noisy vs Clean)
subplot(2, 2, 1);
plot(t, noisy_signal, 'r', 'linewidth', 1); hold on;
plot(t, clean_signal, 'k', 'linewidth', 1.5); hold off;
xlim([0 0.04]); grid on;
title('1. Time Domain: Original Noisy Signal');
xlabel('Time (seconds)'); ylabel('Amplitude');
legend('Noisy Signal', 'Clean Reference', 'Location', 'northeast');

% Panel 2: Time Domain (Filtered vs Clean)
subplot(2, 2, 2);
plot(t, filtered_signal, 'b', 'linewidth', 1.5); hold on;
plot(t, clean_signal, 'k--', 'linewidth', 1); hold off;
xlim([0 0.04]); grid on;
title(sprintf('2. Filtered Signal (RMSE = %.4f)', rmse_val));
xlabel('Time (seconds)'); ylabel('Amplitude');
legend('Filtered Signal', 'Clean Reference', 'Location', 'northeast');

% Panel 3: Frequency Domain (FFT Spectrums)
subplot(2, 2, 3);
% Compute FFT of the filtered signal for comparison
Xf_mag = abs(fft(filtered_signal, NFFT)(1:NFFT/2+1)) / N;
Xf_mag(2:end-1) = 2 * Xf_mag(2:end-1);
Xf_dB = 20 * log10(Xf_mag + eps);
plot(f_axis, X_dB, 'r', 'linewidth', 1); hold on;
plot(f_axis, Xf_dB, 'b', 'linewidth', 1.5); hold off;
xlim([0 fs/2]); grid on;
title('3. Frequency Spectrum: Noisy vs Filtered');
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
legend('Noisy Spectrum', 'Filtered Spectrum', 'Location', 'northeast');

% Panel 4: Filter Frequency Response
subplot(2, 2, 4);
plot(w_response, 20*log10(abs(H)), 'b', 'linewidth', 2); hold on;
line([0 fs/2], [-3 -3], 'color', 'r', 'linestyle', '--', 'linewidth', 1.5); hold off;
xlim([0 fs/2]); ylim([-60 5]); grid on;
title(sprintf('4. Filter Response (Butterworth, Order %d)', filter_order));
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
legend('Magnitude Response', '-3dB Cutoff', 'Location', 'southwest');

fprintf('[OK] Step 6: Visualizations Generated\n');

%% =====================================================================
%  STEP 7: EXPORT DATA & AUDIO
%  =====================================================================
%  Save the processed data and results to disk.
%  =====================================================================

if ~exist('results', 'dir'), mkdir('results'); end

% Export Filtered Audio as WAV (normalized to prevent clipping)
wav_file = 'results/filtered_audio.wav';
audiowrite(wav_file, filtered_signal / max(abs(filtered_signal)) * 0.95, fs);

% Export Plot as High-Res PNG
png_file = 'results/dsp_summary_plot.png';
print(fig, png_file, '-dpng', '-r300');

fprintf('[OK] Step 7: Exported Audio (%s) and Plot (%s)\n', wav_file, png_file);
fprintf('\n========== PIPELINE COMPLETE ==========\n\n');
