%% ========================================================================
%  DSP SIGNAL PROCESSING PIPELINE - COMPACT VERSION
%  ========================================================================
%  This script demonstrates a complete Digital Signal Processing workflow:
%    Input → Analysis → Filtering → Evaluation → Export
%
%  Course  : MS Lab Project
%  Date    : September 2026
%  Tool    : GNU Octave (with signal package)
%  ========================================================================

clc;                                          % Clear the command window
close all;                                    % Close any open figures
clear;                                        % Clear all workspace variables

%% --- Step 0: Load Required Package ---
pkg load signal;                              % Load the signal processing toolbox
fprintf('\n========== DSP SIGNAL PROCESSING PIPELINE ==========\n\n');

%% =====================================================================
%  STEP 1: GENERATE INPUT SIGNAL (Synthetic)
%  =====================================================================
%  We create a clean test signal composed of three sine waves at
%  different frequencies, then corrupt it with additive white Gaussian
%  noise to simulate a real-world noisy measurement.
%  =====================================================================

fs       = 8000;                              % Sampling frequency in Hz
duration = 1.0;                               % Signal duration in seconds
t = (0 : 1/fs : duration - 1/fs)';           % Time vector (column), N samples
N = length(t);                                % Total number of samples

% --- Build a clean multi-tone signal ---
f1 = 200;                                    % Low frequency component (Hz)
f2 = 600;                                    % Mid frequency component (Hz)
f3 = 2500;                                   % High frequency component (Hz)

clean = sin(2*pi*f1*t)      ...              % 200 Hz fundamental tone
      + 0.6*sin(2*pi*f2*t)  ...              % 600 Hz harmonic (60% amplitude)
      + 0.3*sin(2*pi*f3*t);                  % 2500 Hz high-freq component (30%)

% --- Add white Gaussian noise at a target SNR ---
target_snr_dB = 10;                           % Desired Signal-to-Noise Ratio in dB
sig_power   = mean(clean .^ 2);              % Average power of the clean signal
noise_power = sig_power / 10^(target_snr_dB/10); % Required noise power for target SNR
noise  = sqrt(noise_power) * randn(N, 1);   % Generate white Gaussian noise
noisy  = clean + noise;                      % Add noise to clean signal

fprintf('Step 1: Signal Generated\n');
fprintf('  Components   : %d Hz + %d Hz + %d Hz\n', f1, f2, f3);
fprintf('  Sample Rate  : %d Hz\n', fs);
fprintf('  Duration     : %.1f s (%d samples)\n', duration, N);
fprintf('  Added Noise  : White Gaussian, target SNR = %d dB\n\n', target_snr_dB);

%% =====================================================================
%  STEP 2: TIME DOMAIN ANALYSIS
%  =====================================================================
%  Visualize the signal in the time domain to observe its waveform
%  shape, amplitude, and the visible effect of noise contamination.
%  =====================================================================

figure(1, 'position', [50 400 900 500]);      % Create figure with specified size

subplot(2,1,1);                               % Upper panel
plot(t, clean, 'b', 'linewidth', 1.2);       % Plot the clean signal in blue
grid on;                                      % Enable grid for readability
xlabel('Time (s)');                           % Label x-axis
ylabel('Amplitude');                          % Label y-axis
title('Clean Signal (200 Hz + 600 Hz + 2500 Hz)'); % Descriptive title
xlim([0 0.03]);                               % Zoom to first 30 ms for detail

subplot(2,1,2);                               % Lower panel
plot(t, noisy, 'r', 'linewidth', 0.8);       % Plot the noisy signal in red
grid on;                                      % Enable grid
xlabel('Time (s)');                           % Label x-axis
ylabel('Amplitude');                          % Label y-axis
title(sprintf('Noisy Signal (SNR = %d dB)', target_snr_dB)); % Show SNR in title
xlim([0 0.03]);                               % Zoom to first 30 ms

% --- Compute time-domain statistics ---
rms_val   = sqrt(mean(noisy .^ 2));          % Root Mean Square value
peak_val  = max(abs(noisy));                 % Peak amplitude
crest     = peak_val / rms_val;              % Crest factor = Peak / RMS
zc_count  = sum(abs(diff(sign(noisy))) > 0); % Count zero crossings (sign changes)

fprintf('Step 2: Time Domain Analysis\n');
fprintf('  RMS Value       : %.4f\n', rms_val);
fprintf('  Peak Amplitude  : %.4f\n', peak_val);
fprintf('  Crest Factor    : %.4f\n', crest);
fprintf('  Zero Crossings  : %d\n\n', zc_count);

%% =====================================================================
%  STEP 3: FFT (FREQUENCY DOMAIN) ANALYSIS
%  =====================================================================
%  Apply the Fast Fourier Transform to convert the signal from the
%  time domain to the frequency domain. This reveals the individual
%  frequency components and the noise spectrum.
%  =====================================================================

NFFT  = 2^nextpow2(N);                       % Zero-pad to next power of 2 for FFT
X     = fft(noisy, NFFT);                    % Compute the FFT of the noisy signal
X_mag = abs(X(1:NFFT/2+1)) / N;             % Single-sided magnitude (normalized)
X_mag(2:end-1) = 2 * X_mag(2:end-1);        % Double non-DC/Nyquist bins (single-sided)
X_dB  = 20 * log10(X_mag + eps);            % Convert magnitude to decibels (dB)
f_axis = (0:NFFT/2) * fs / NFFT;            % Frequency axis in Hz

figure(2, 'position', [50 50 900 400]);       % Create figure for FFT plot
plot(f_axis, X_dB, 'b', 'linewidth', 1.0);  % Plot magnitude spectrum in blue
grid on;                                      % Enable grid
xlabel('Frequency (Hz)');                     % Label x-axis
ylabel('Magnitude (dB)');                     % Label y-axis
title('FFT Magnitude Spectrum of Noisy Signal'); % Descriptive title
xlim([0 fs/2]);                               % Show up to Nyquist frequency

% --- Mark the three signal peaks on the plot ---
hold on;                                      % Keep existing plot
for fi = [f1, f2, f3]                        % Loop through known frequencies
  [~, idx] = min(abs(f_axis - fi));          % Find nearest FFT bin to each frequency
  plot(f_axis(idx), X_dB(idx), 'ro', ...     % Mark peak with a red circle
       'markersize', 10, 'linewidth', 2);
  text(f_axis(idx)+50, X_dB(idx)+3, ...      % Add a label next to the marker
       sprintf('%d Hz', fi), 'fontsize', 9);
end
hold off;                                     % Release plot hold

fprintf('Step 3: FFT Analysis Complete\n');
fprintf('  FFT Size         : %d points\n', NFFT);
fprintf('  Freq. Resolution : %.2f Hz\n', fs/NFFT);
fprintf('  Detected Peaks   : %d Hz, %d Hz, %d Hz\n\n', f1, f2, f3);

%% =====================================================================
%  STEP 4: NOISE ANALYSIS
%  =====================================================================
%  Estimate the noise floor from the spectrum and compute the power
%  distribution across frequency bands.
%  =====================================================================

noise_floor_dB = median(X_dB);                % Median of spectrum estimates noise floor
signal_bins    = X_dB > (noise_floor_dB + 10);% Bins 10 dB above floor are "signal"
noise_bins     = ~signal_bins;                % Remaining bins are "noise"
est_snr = 10*log10(mean(X_mag(signal_bins).^2) ...  % Estimate SNR from spectrum
               / mean(X_mag(noise_bins).^2));

fprintf('Step 4: Noise Analysis\n');
fprintf('  Noise Floor      : %.1f dB\n', noise_floor_dB);
fprintf('  Estimated SNR    : %.1f dB (actual: %d dB)\n\n', est_snr, target_snr_dB);

%% =====================================================================
%  STEP 5: FILTER DESIGN
%  =====================================================================
%  Design a 6th-order Butterworth low-pass filter with a cutoff at
%  1000 Hz. This will preserve the 200 Hz and 600 Hz components while
%  removing the 2500 Hz component and most of the high-frequency noise.
%  =====================================================================

filter_order = 6;                             % Filter order (steepness of rolloff)
fc           = 1000;                          % Cutoff frequency in Hz
Wn           = fc / (fs/2);                  % Normalize cutoff to Nyquist (0 to 1)

[b, a] = butter(filter_order, Wn, 'low');    % Design Butterworth LPF coefficients

% --- Plot frequency response of the designed filter ---
[H, w] = freqz(b, a, 1024, fs);             % Compute frequency response
H_dB   = 20*log10(abs(H));                  % Magnitude in dB

figure(3, 'position', [500 400 700 400]);     % Create figure for filter response
plot(w, H_dB, 'b', 'linewidth', 1.5);       % Plot magnitude response curve
grid on;                                      % Enable grid
xlabel('Frequency (Hz)');                     % Label x-axis
ylabel('Magnitude (dB)');                     % Label y-axis
title(sprintf('%dth Order Butterworth LPF (fc = %d Hz)', filter_order, fc));
hold on;                                      % Keep plot
line([0 fs/2], [-3 -3], 'color','r', ...     % Draw -3 dB reference line (red dashed)
     'linestyle','--', 'linewidth', 1);
legend('Filter Response', '-3 dB Line');      % Add legend
hold off;

fprintf('Step 5: Filter Designed\n');
fprintf('  Type             : Butterworth (Low-Pass)\n');
fprintf('  Order            : %d\n', filter_order);
fprintf('  Cutoff Frequency : %d Hz\n', fc);
fprintf('  Normalized Wn    : %.4f\n\n', Wn);

%% =====================================================================
%  STEP 6: APPLY FILTER TO NOISY SIGNAL
%  =====================================================================
%  Apply the filter using filtfilt() for zero-phase (no time delay)
%  filtering. This processes the signal forward and backward through
%  the filter, cancelling out any phase distortion.
%  =====================================================================

filtered = filtfilt(b, a, noisy);            % Zero-phase forward-backward filtering

fprintf('Step 6: Filter Applied (zero-phase filtfilt)\n');
fprintf('  Input RMS        : %.4f\n', sqrt(mean(noisy.^2)));
fprintf('  Output RMS       : %.4f\n\n', sqrt(mean(filtered.^2)));

%% =====================================================================
%  STEP 7: PERFORMANCE EVALUATION (SNR & RMSE)
%  =====================================================================
%  Compare the filtered signal against the original clean signal to
%  measure how well the filter recovered the desired signal from noise.
%  =====================================================================

% --- SNR Calculation ---
noise_before = noisy - clean;                 % Noise in the original noisy signal
noise_after  = filtered - clean;             % Residual error after filtering
snr_before = 10*log10(mean(clean.^2) / mean(noise_before.^2)); % SNR before filtering
snr_after  = 10*log10(mean(clean.^2) / mean(noise_after.^2));  % SNR after filtering
snr_improvement = snr_after - snr_before;    % How much SNR improved (dB)

% --- RMSE Calculation ---
rmse_before = sqrt(mean(noise_before .^ 2)); % RMSE before filtering
rmse_after  = sqrt(mean(noise_after .^ 2));  % RMSE after filtering

% --- Correlation ---
r = corr(clean, filtered);                   % Pearson correlation (1 = perfect match)

fprintf('Step 7: Performance Metrics\n');
fprintf('  ┌───────────────────────────────────────────┐\n');
fprintf('  │  SNR Before Filtering  : %7.2f dB       │\n', snr_before);
fprintf('  │  SNR After Filtering   : %7.2f dB       │\n', snr_after);
fprintf('  │  SNR Improvement       : %7.2f dB       │\n', snr_improvement);
fprintf('  │  RMSE Before           : %7.4f          │\n', rmse_before);
fprintf('  │  RMSE After            : %7.4f          │\n', rmse_after);
fprintf('  │  Correlation (r)       : %7.4f          │\n', r);
fprintf('  └───────────────────────────────────────────┘\n\n');

%% =====================================================================
%  STEP 8: COMPARISON PLOTS (Before vs After)
%  =====================================================================
%  Visual side-by-side comparison showing the effect of filtering
%  in both time and frequency domains.
%  =====================================================================

figure(4, 'position', [100 50 1000 700]);     % Create large comparison figure

% --- Panel 1: Noisy signal (time domain) ---
subplot(3,2,1);
plot(t, noisy, 'r', 'linewidth', 0.8);       % Plot noisy signal in red
grid on; xlabel('Time (s)'); ylabel('Amplitude');
title('Original Noisy Signal'); xlim([0 0.03]);

% --- Panel 2: Filtered signal (time domain) ---
subplot(3,2,2);
plot(t, filtered, 'b', 'linewidth', 1.0);    % Plot filtered signal in blue
grid on; xlabel('Time (s)'); ylabel('Amplitude');
title('Filtered Signal'); xlim([0 0.03]);

% --- Panel 3: Overlay of clean vs filtered ---
subplot(3,2,3);
plot(t, clean, 'g', 'linewidth', 1.2);       % Clean reference in green
hold on;
plot(t, filtered, 'b--', 'linewidth', 1.0);  % Filtered in blue dashed
hold off;
grid on; xlabel('Time (s)'); ylabel('Amplitude');
title('Clean (green) vs Filtered (blue)'); xlim([0 0.03]);
legend('Clean', 'Filtered', 'location', 'northeast');

% --- Panel 4: Error signal (clean - filtered) ---
subplot(3,2,4);
plot(t, clean - filtered, 'm', 'linewidth', 0.8); % Error signal in magenta
grid on; xlabel('Time (s)'); ylabel('Error');
title(sprintf('Error Signal (RMSE = %.4f)', rmse_after)); xlim([0 0.03]);

% --- Panel 5: FFT comparison (noisy vs filtered) ---
X_filt     = fft(filtered, NFFT);            % FFT of filtered signal
X_filt_mag = abs(X_filt(1:NFFT/2+1)) / N;   % Normalized magnitude
X_filt_mag(2:end-1) = 2*X_filt_mag(2:end-1);% Single-sided correction
X_filt_dB  = 20*log10(X_filt_mag + eps);     % Convert to dB

subplot(3,2,5);
plot(f_axis, X_dB, 'r', 'linewidth', 0.8);  % Noisy spectrum in red
hold on;
plot(f_axis, X_filt_dB, 'b', 'linewidth', 1.2); % Filtered spectrum in blue
hold off;
grid on; xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Spectrum: Noisy (red) vs Filtered (blue)');
legend('Noisy', 'Filtered', 'location', 'northeast');
xlim([0 fs/2]);

% --- Panel 6: Metrics summary text box ---
subplot(3,2,6);
axis off;                                     % Hide axes for text display
text(0.1, 0.85, 'PERFORMANCE SUMMARY', 'fontsize', 13, 'fontweight', 'bold');
text(0.1, 0.70, sprintf('SNR Before  : %.2f dB', snr_before), 'fontsize', 11);
text(0.1, 0.58, sprintf('SNR After   : %.2f dB', snr_after), 'fontsize', 11);
text(0.1, 0.46, sprintf('Improvement : %.2f dB', snr_improvement), ...
     'fontsize', 11, 'color', [0 0.5 0]);    % Green color for improvement
text(0.1, 0.30, sprintf('RMSE Before : %.4f', rmse_before), 'fontsize', 11);
text(0.1, 0.18, sprintf('RMSE After  : %.4f', rmse_after), 'fontsize', 11);
text(0.1, 0.04, sprintf('Correlation : %.4f', r), 'fontsize', 11);

fprintf('Step 8: Comparison Plots Generated (Figure 4)\n\n');

%% =====================================================================
%  STEP 9: EXPORT RESULTS
%  =====================================================================
%  Save filtered audio as WAV, signal data as CSV, and all figures
%  as high-resolution PNG images for the lab report.
%  =====================================================================

% --- Create output directory ---
out_dir = 'results';                          % Output folder name
if ~exist(out_dir, 'dir')                     % Check if it already exists
  mkdir(out_dir);                             % Create it if not
end

% --- Export filtered audio as WAV ---
wav_path = fullfile(out_dir, 'filtered_output.wav'); % Output file path
audiowrite(wav_path, filtered / max(abs(filtered)) * 0.95, fs); % Normalize & save
fprintf('Step 9: Exports\n');
fprintf('  WAV saved : %s\n', wav_path);

% --- Export signal data as CSV ---
csv_path = fullfile(out_dir, 'signal_data.csv');     % CSV output path
fid = fopen(csv_path, 'w');                          % Open file for writing
fprintf(fid, 'Time_s,Clean,Noisy,Filtered,Error\n'); % Write CSV header row
fclose(fid);                                         % Close after writing header
data_matrix = [t, clean, noisy, filtered, clean-filtered]; % Combine all data columns
dlmwrite(csv_path, data_matrix, '-append', ...       % Append numeric data
         'delimiter', ',', 'precision', '%.6f');
fprintf('  CSV saved : %s\n', csv_path);

% --- Export all figures as PNG (300 DPI) ---
for fig_num = 1:4                                    % Loop through all 4 figures
  png_path = fullfile(out_dir, sprintf('figure_%d.png', fig_num));
  print(figure(fig_num), png_path, '-dpng', '-r300');% Save as high-res PNG
  fprintf('  PNG saved : %s\n', png_path);
end

%% =====================================================================
%  DONE — Summary
%  =====================================================================

fprintf('\n========== PIPELINE COMPLETE ==========\n');
fprintf('  Signal     : %d Hz + %d Hz + %d Hz\n', f1, f2, f3);
fprintf('  Filter     : %dth order Butterworth LPF @ %d Hz\n', filter_order, fc);
fprintf('  SNR Gain   : %.2f dB improvement\n', snr_improvement);
fprintf('  Correlation: %.4f\n', r);
fprintf('  Results in : %s/\n', out_dir);
fprintf('=========================================\n\n');
