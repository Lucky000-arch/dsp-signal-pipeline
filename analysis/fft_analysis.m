function [f, magnitude, phase] = fft_analysis(signal, fs, fig_num)
    % FFT_ANALYSIS Computes the Fast Fourier Transform of a signal.
    %
    % Usage: [f, magnitude, phase] = fft_analysis(signal, fs, fig_num)
    %
    % Inputs:
    %   signal  - The input time-domain signal vector
    %   fs      - Sampling frequency in Hz
    %   fig_num - (Optional) Figure number for plotting. Defaults to 2.
    %
    % Outputs:
    %   f         - Single-sided frequency vector in Hz
    %   magnitude - Single-sided magnitude spectrum in dB
    %   phase     - Phase spectrum in degrees
    
    if nargin < 2
        error('Not enough input arguments. signal and fs are required.');
    end
    if nargin < 3
        fig_num = 2;
    end
    
    % Ensure signal is a column vector
    signal = signal(:);
    L = length(signal);
    
    % Determine next power of 2 for optimal FFT performance (zero-padding)
    N = 2^nextpow2(L);
    
    % Compute the Fast Fourier Transform
    X = fft(signal, N);
    
    % Compute the two-sided spectrum P2
    P2 = X / N;
    
    % Compute the single-sided spectrum P1
    P1 = P2(1:N/2+1);
    % Double the amplitude of non-DC and non-Nyquist frequencies
    P1(2:end-1) = 2*P1(2:end-1);
    
    % Frequency vector (single-sided)
    f = fs * (0:(N/2)) / N;
    f = f(:);
    
    % Magnitude in Decibels (dB), adding eps to avoid log10(0)
    magnitude = 20*log10(abs(P1) + eps);
    
    % Phase in degrees (unwrap to remove phase jumps of 2*pi)
    phase = unwrap(angle(P1)) * (180/pi);
    
    % Power Spectral Density (PSD)
    % PSD normalizes power by frequency bin width
    PSD = abs(P1).^2 / (N*fs);
    PSD_dB = 10*log10(PSD + eps);
    
    % Plotting
    figure(fig_num);
    clf;
    
    % Panel 1: Magnitude spectrum
    subplot(3,1,1);
    plot(f, magnitude);
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');
    title('Single-Sided Magnitude Spectrum');
    
    % Panel 2: Phase spectrum
    subplot(3,1,2);
    plot(f, phase);
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('Phase (degrees)');
    title('Phase Spectrum');
    
    % Panel 3: Power Spectral Density
    subplot(3,1,3);
    plot(f, PSD_dB);
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('PSD (dB/Hz)');
    title('Power Spectral Density');
end
