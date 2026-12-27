function freq_info = frequency_analysis(signal, fs, fig_num)
    % FREQUENCY_ANALYSIS Performs advanced frequency domain analysis.
    %
    % Usage: freq_info = frequency_analysis(signal, fs, fig_num)
    
    pkg load signal; % Required for specgram and potentially findpeaks
    
    if nargin < 2
        error('Not enough input arguments. signal and fs are required.');
    end
    if nargin < 3
        fig_num = 3;
    end
    
    signal = signal(:);
    L = length(signal);
    N = 2^nextpow2(L);
    
    % Compute FFT
    X = fft(signal, N);
    P2 = X / N;
    P1 = P2(1:N/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    
    f = fs * (0:(N/2))' / N;
    magnitude_linear = abs(P1);
    
    % Peak detection threshold (mean + 2*std of magnitude)
    thresh = mean(magnitude_linear) + 2*std(magnitude_linear);
    
    % Peak detection
    try
        [pks, locs] = findpeaks(magnitude_linear, 'MinPeakHeight', thresh);
    catch
        % Fallback manual peak detection if findpeaks is not fully supported
        locs = find(magnitude_linear(2:end-1) > magnitude_linear(1:end-2) & ...
                    magnitude_linear(2:end-1) > magnitude_linear(3:end) & ...
                    magnitude_linear(2:end-1) > thresh) + 1;
        pks = magnitude_linear(locs);
    end
    
    peak_freqs = f(locs);
    
    if isempty(peak_freqs)
        fundamental = NaN;
        harmonics = [];
    else
        % Fundamental frequency estimation: frequency of the highest peak
        [~, max_idx] = max(pks);
        fundamental = peak_freqs(max_idx);
        
        % Harmonic analysis (identify peaks that are integer multiples within 5% tolerance)
        harmonics = [];
        for i = 1:length(peak_freqs)
            ratio = peak_freqs(i) / fundamental;
            if abs(ratio - round(ratio)) < 0.05 && round(ratio) > 1
                harmonics = [harmonics; peak_freqs(i)];
            end
        end
    end
    
    % Bandwidth estimation (-3dB points around fundamental)
    if ~isnan(fundamental)
        fund_idx = locs(max_idx);
        peak_mag = magnitude_linear(fund_idx);
        thresh_3db = peak_mag / sqrt(2); % -3dB in linear magnitude is 1/sqrt(2)
        
        % Find left -3dB point
        idx_left = fund_idx;
        while idx_left > 1 && magnitude_linear(idx_left) > thresh_3db
            idx_left = idx_left - 1;
        end
        % Find right -3dB point
        idx_right = fund_idx;
        while idx_right < length(f) && magnitude_linear(idx_right) > thresh_3db
            idx_right = idx_right + 1;
        end
        bw = f(idx_right) - f(idx_left);
    else
        bw = NaN;
    end
    
    % Struct Population
    freq_info.fundamental = fundamental;
    freq_info.peaks = peak_freqs;
    freq_info.peak_magnitudes = pks;
    freq_info.harmonics = harmonics;
    freq_info.bandwidth_3dB = bw;
    freq_info.num_peaks = length(peak_freqs);
    
    % Plotting
    figure(fig_num);
    clf;
    
    % Panel 1: Magnitude spectrum with detected peaks
    subplot(2,1,1);
    plot(f, magnitude_linear);
    hold on;
    plot(peak_freqs, pks, 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (Linear)');
    title('Magnitude Spectrum with Detected Peaks');
    legend('Magnitude', 'Peaks');
    hold off;
    
    % Panel 2: Spectrogram
    subplot(2,1,2);
    try
        % Using specgram from signal package
        specgram(signal, 512, fs, hamming(512), 256);
        title('Spectrogram');
        colorbar;
    catch
        % Fallback if specgram fails
        title('Spectrogram function failed or unavailable');
    end
end
