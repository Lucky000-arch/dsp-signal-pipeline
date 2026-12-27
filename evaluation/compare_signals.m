function metrics = compare_signals(original, filtered, clean, fs, fig_num)
% COMPARE_SIGNALS Compares original and filtered signals and calculates metrics.
%
% Usage:
%   metrics = compare_signals(original, filtered, clean, fs, fig_num)

    if nargin < 5
        fig_num = 6;
    end

    original = original(:);
    filtered = filtered(:);
    if ~isempty(clean)
        clean = clean(:);
    end

    metrics = struct();
    metrics.rms_original = sqrt(mean(original.^2));
    metrics.rms_filtered = sqrt(mean(filtered.^2));

    figure(fig_num);
    clf;
    
    has_clean = ~isempty(clean);

    % Top-left: Original (noisy) waveform
    subplot(3,2,1);
    plot((0:length(original)-1)/fs, original, 'r');
    title('Original (Noisy) Waveform');
    xlabel('Time (s)');
    ylabel('Amplitude');
    grid on;

    % Top-right: Filtered waveform
    subplot(3,2,2);
    plot((0:length(filtered)-1)/fs, filtered, 'b');
    title('Filtered Waveform');
    xlabel('Time (s)');
    ylabel('Amplitude');
    grid on;

    if has_clean
        len = min([length(original), length(filtered), length(clean)]);
        original = original(1:len);
        filtered = filtered(1:len);
        clean = clean(1:len);
        
        % Middle-left: Overlay of clean (green) vs filtered (blue)
        subplot(3,2,3);
        plot((0:len-1)/fs, clean, 'g', 'LineWidth', 1.5);
        hold on;
        plot((0:len-1)/fs, filtered, 'b', 'LineWidth', 1);
        title('Clean vs Filtered');
        xlabel('Time (s)');
        ylabel('Amplitude');
        legend('Clean', 'Filtered');
        grid on;

        % Middle-right: Error signal
        subplot(3,2,4);
        err_sig = clean - filtered;
        plot((0:len-1)/fs, err_sig, 'k');
        title('Error Signal (Clean - Filtered)');
        xlabel('Time (s)');
        ylabel('Amplitude');
        grid on;

        % Metrics computation
        metrics.snr_before = compute_snr(clean, original);
        metrics.snr_after = compute_snr(clean, filtered);
        metrics.snr_improvement = metrics.snr_after - metrics.snr_before;
        [metrics.rmse, ~] = compute_rmse(clean, filtered);
        metrics.correlation = corr(clean, filtered);
    else
        len = min(length(original), length(filtered));
        original = original(1:len);
        filtered = filtered(1:len);
    end

    % Bottom-left: FFT overlay
    subplot(3,2,5);
    N = 2^nextpow2(len);
    f = (0:N/2-1) * (fs / N);
    
    fft_orig = abs(fft(original, N)) / len;
    fft_filt = abs(fft(filtered, N)) / len;
    
    plot(f, 20*log10(fft_orig(1:N/2) + eps), 'r');
    hold on;
    plot(f, 20*log10(fft_filt(1:N/2) + eps), 'b');
    title('Magnitude Spectra');
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');
    legend('Original', 'Filtered');
    grid on;

    % Bottom-right: Text box with metrics
    subplot(3,2,6);
    axis off;
    if has_clean
        info_str = sprintf('Metrics:\nSNR Before: %.2f dB\nSNR After: %.2f dB\nSNR Improvement: %.2f dB\nRMSE: %.6f\nCorrelation: %.4f', ...
            metrics.snr_before, metrics.snr_after, metrics.snr_improvement, metrics.rmse, metrics.correlation);
    else
        info_str = sprintf('Metrics:\nRMS Original: %.4f\nRMS Filtered: %.4f\n(No clean signal provided)', ...
            metrics.rms_original, metrics.rms_filtered);
    end
    text(0.1, 0.5, info_str, 'FontSize', 12, 'VerticalAlignment', 'middle');
end
