function filter_response(b, a, fs, fig_num)
% FILTER_RESPONSE Plots the magnitude, phase, group delay, and pole-zero plot of a filter.
%
% Usage:
%   filter_response(b, a, fs, fig_num)

    pkg load signal;

    if nargin < 4
        fig_num = 5;
    end

    if isempty(a) || (isscalar(a) && a == 1)
        a = 1;
    end

    N = 1024;
    [H, w] = freqz(b, a, N, fs);
    mag_db = 20 * log10(abs(H) + eps);
    phase_deg = unwrap(angle(H)) * (180 / pi);
    
    [gd, w_gd] = grpdelay(b, a, N, fs);

    figure(fig_num);
    clf;

    % Panel 1: Magnitude Response
    subplot(2,2,1);
    plot(w, mag_db, 'b', 'LineWidth', 1.5);
    hold on;
    % Mark -3dB line
    max_mag = max(mag_db);
    plot([w(1), w(end)], [max_mag - 3, max_mag - 3], 'r--', 'LineWidth', 1);
    grid on;
    title('Magnitude Response');
    xlabel('Frequency (Hz)');
    ylabel('Magnitude (dB)');

    % Panel 2: Phase Response
    subplot(2,2,2);
    plot(w, phase_deg, 'b', 'LineWidth', 1.5);
    grid on;
    title('Phase Response');
    xlabel('Frequency (Hz)');
    ylabel('Phase (degrees)');

    % Panel 3: Group Delay
    subplot(2,2,3);
    plot(w_gd, gd, 'b', 'LineWidth', 1.5);
    grid on;
    title('Group Delay');
    xlabel('Frequency (Hz)');
    ylabel('Group Delay (samples)');

    % Panel 4: Pole-Zero Plot
    subplot(2,2,4);
    zplane(b, a);
    title('Pole-Zero Plot');
end
