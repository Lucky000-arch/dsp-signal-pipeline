function snr_db = compute_snr(clean, noisy_or_filtered)
% COMPUTE_SNR Calculates the Signal-to-Noise Ratio (SNR) in dB.
%
% Usage:
%   snr_db = compute_snr(clean, noisy_or_filtered)

    if nargin < 2
        error('Requires two inputs: clean signal and noisy/filtered signal.');
    end

    % Ensure column vectors
    clean = clean(:);
    noisy_or_filtered = noisy_or_filtered(:);

    % Handle length mismatch
    len = min(length(clean), length(noisy_or_filtered));
    clean = clean(1:len);
    noisy_or_filtered = noisy_or_filtered(1:len);

    noise = noisy_or_filtered - clean;
    
    clean_power = mean(clean.^2);
    noise_power = mean(noise.^2);

    if noise_power == 0
        snr_db = Inf;
    else
        snr_db = 10 * log10(clean_power / noise_power);
    end

    fprintf('Computed SNR: %.2f dB\n', snr_db);
end
