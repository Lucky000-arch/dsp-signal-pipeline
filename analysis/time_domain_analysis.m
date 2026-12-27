function stats = time_domain_analysis(signal, fs, fig_num)
    % TIME_DOMAIN_ANALYSIS Performs comprehensive time-domain analysis on a signal.
    %
    % Usage: stats = time_domain_analysis(signal, fs, fig_num)
    % 
    % Inputs:
    %   signal  - The input time-domain signal vector
    %   fs      - Sampling frequency in Hz
    %   fig_num - (Optional) Figure number for plotting. Defaults to 1.
    %
    % Outputs:
    %   stats   - Struct containing computed time-domain statistics
    
    pkg load signal; % Required for hilbert transform
    
    if nargin < 2
        error('Not enough input arguments. signal and fs are required.');
    end
    if nargin < 3
        fig_num = 1;
    end
    
    % Ensure signal is a column vector
    signal = signal(:);
    
    N = length(signal);
    t = (0:N-1)' / fs;
    
    % Compute basic statistics
    % Mean computes the average amplitude (DC offset)
    stats.mean = mean(signal);
    % RMS (Root Mean Square) is a measure of the signal's power/energy content
    stats.rms = sqrt(mean(signal.^2));
    % Peak is the maximum absolute amplitude
    stats.peak = max(abs(signal));
    % Crest Factor is the ratio of peak to RMS (indicates peakiness of the signal)
    stats.crest_factor = stats.peak / stats.rms;
    % Standard deviation is the AC component's RMS (if zero mean)
    stats.std_dev = std(signal);
    
    % Zero crossings (count sign changes to estimate frequency content simply)
    stats.zero_crossings = sum(abs(diff(sign(signal))) > 0) / 2;
    
    % Signal duration in seconds
    stats.duration = N / fs;
    % Total signal energy (sum of squared amplitudes)
    stats.energy = sum(signal.^2);
    
    % Print stats in formatted table
    fprintf('--- Time Domain Statistics ---\n');
    fprintf('Mean:           %g\n', stats.mean);
    fprintf('RMS:            %g\n', stats.rms);
    fprintf('Peak:           %g\n', stats.peak);
    fprintf('Crest Factor:   %g\n', stats.crest_factor);
    fprintf('Std Dev:        %g\n', stats.std_dev);
    fprintf('Zero Crossings: %g\n', stats.zero_crossings);
    fprintf('Duration:       %g s\n', stats.duration);
    fprintf('Energy:         %g\n', stats.energy);
    
    % Plotting
    figure(fig_num);
    clf;
    
    % Panel 1: Full waveform
    subplot(2,2,1);
    plot(t, signal);
    grid on;
    xlabel('Time (s)');
    ylabel('Amplitude');
    title('Full Waveform');
    
    % Panel 2: Zoomed view (first 50ms)
    zoom_time = min(0.05, stats.duration);
    zoom_samples = round(zoom_time * fs);
    if zoom_samples < 2
        zoom_samples = N;
    end
    subplot(2,2,2);
    plot(t(1:zoom_samples), signal(1:zoom_samples));
    grid on;
    xlabel('Time (s)');
    ylabel('Amplitude');
    title(sprintf('Zoomed View (First %g ms)', zoom_time * 1000));
    
    % Panel 3: Signal envelope
    % Hilbert transform is used to find the analytic signal whose magnitude is the envelope
    envelope = abs(hilbert(signal));
    subplot(2,2,3);
    plot(t, signal, 'b', t, envelope, 'r', 'LineWidth', 1.5);
    grid on;
    xlabel('Time (s)');
    ylabel('Amplitude');
    title('Signal and Envelope');
    legend('Signal', 'Envelope');
    
    % Panel 4: Amplitude histogram
    subplot(2,2,4);
    hist(signal, 50);
    grid on;
    xlabel('Amplitude');
    ylabel('Count');
    title('Amplitude Histogram');
end
