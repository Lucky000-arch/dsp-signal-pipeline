function noise_info = noise_analysis(signal, fs, fig_num)
    % NOISE_ANALYSIS Analyzes noise characteristics in a signal.
    %
    % Usage: noise_info = noise_analysis(signal, fs, fig_num)
    
    if nargin < 2
        error('Not enough input arguments. signal and fs are required.');
    end
    if nargin < 3
        fig_num = 4;
    end
    
    signal = signal(:);
    L = length(signal);
    N = 2^nextpow2(L);
    
    % Compute PSD
    X = fft(signal, N);
    P2 = X / N;
    P1 = P2(1:N/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    f = fs * (0:(N/2))' / N;
    
    PSD = abs(P1).^2 / (N*fs);
    
    % Noise floor estimation
    % Median of lower 50% of spectral bins (robust to peaks)
    sorted_PSD = sort(PSD);
    noise_floor_linear = median(sorted_PSD(1:floor(end/2)));
    noise_floor_db = 10*log10(noise_floor_linear + eps);
    
    % Signal vs noise separation
    % Peaks above noise_floor + 10dB are signal, rest is noise
    signal_bins = PSD > (noise_floor_linear * 10); 
    
    signal_power = sum(PSD(signal_bins));
    noise_power = sum(PSD(~signal_bins));
    
    % Estimated SNR
    if noise_power > 0
        snr_est = 10*log10(signal_power / noise_power);
    else
        snr_est = Inf;
    end
    
    % Noise type identification by spectral slope
    % Exclude DC
    f_valid = f(2:end);
    PSD_valid = PSD(2:end);
    
    log_f = log10(f_valid + eps);
    log_PSD = log10(PSD_valid + eps);
    
    % Fit a line to log(PSD) vs log(f)
    p = polyfit(log_f, log_PSD, 1);
    slope = p(1);
    
    if slope > -0.5 && slope < 0.5
        noise_type = 'White (~0)';
    elseif slope <= -0.5 && slope > -1.5
        noise_type = 'Pink (~-1)';
    elseif slope <= -1.5
        noise_type = 'Brown (~-2)';
    else
        noise_type = 'Other';
    end
    
    % Power in frequency bands
    band1_idx = f >= 0 & f < 100;
    band2_idx = f >= 100 & f < 1000;
    band3_idx = f >= 1000 & f < 5000;
    band4_idx = f >= 5000;
    
    power_bands = [sum(PSD(band1_idx)), sum(PSD(band2_idx)), ...
                   sum(PSD(band3_idx)), sum(PSD(band4_idx))];
                   
    % Amplitude distribution (Test for Gaussianity)
    noise_info.kurtosis = kurtosis(signal);
    noise_info.skewness = skewness(signal);
    
    % Output Struct
    noise_info.noise_floor_db = noise_floor_db;
    noise_info.snr_est = snr_est;
    noise_info.slope = slope;
    noise_info.noise_type = noise_type;
    noise_info.power_bands = power_bands;
    
    % Plotting
    figure(fig_num);
    clf;
    
    % Panel 1: PSD with noise floor line
    subplot(2,2,1);
    plot(f, 10*log10(PSD + eps));
    hold on;
    % Draw horizontal line for noise floor
    plot([f(1), f(end)], [noise_floor_db, noise_floor_db], 'r--', 'LineWidth', 1.5);
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('PSD (dB/Hz)');
    title('PSD with Noise Floor');
    legend('PSD', 'Noise Floor');
    
    % Panel 2: Log-log PSD plot with fitted slope line
    subplot(2,2,2);
    plot(log_f, log_PSD);
    hold on;
    plot(log_f, polyval(p, log_f), 'r-', 'LineWidth', 1.5);
    grid on;
    xlabel('log(Frequency)');
    ylabel('log(PSD)');
    title(sprintf('Noise Type ID (Slope: %.2f)', slope));
    legend('Data', 'Fit');
    
    % Panel 3: Amplitude distribution histogram with Gaussian fit
    subplot(2,2,3);
    [counts, edges] = hist(signal, 50);
    centers = (edges(1:end-1) + edges(2:end))/2;
    bar(centers, counts, 'FaceColor', [0.7 0.7 0.7]);
    hold on;
    mu = mean(signal);
    sigma = std(signal);
    % Calculate equivalent Gaussian distribution
    y_fit = (1/(sigma*sqrt(2*pi))) * exp(-0.5*((centers-mu)/sigma).^2);
    % Scale to match histogram area
    bin_width = centers(2) - centers(1);
    y_fit = y_fit * sum(counts) * bin_width;
    plot(centers, y_fit, 'r-', 'LineWidth', 1.5);
    grid on;
    xlabel('Amplitude');
    ylabel('Count');
    title(sprintf('Dist (Kurt: %.2f, Skew: %.2f)', noise_info.kurtosis, noise_info.skewness));
    
    % Panel 4: Band power bar chart
    subplot(2,2,4);
    bar(1:4, 10*log10(power_bands + eps));
    set(gca, 'XTickLabel', {'0-100Hz', '100-1kHz', '1k-5kHz', '>5kHz'});
    grid on;
    ylabel('Power (dB)');
    title('Band Power');
end
