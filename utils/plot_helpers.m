function helpers = plot_helpers()
% PLOT_HELPERS Provides a struct containing helper functions for consistent
% plot styling across the DSP project.

    helpers.style_figure = @style_figure;
    helpers.get_colors = @get_colors;
    helpers.styled_plot = @styled_plot;
    helpers.styled_stem = @styled_stem;
    helpers.add_time_labels = @add_time_labels;
    helpers.add_freq_labels = @add_freq_labels;
end

function style_figure(fig_handle, title_str)
% STYLE_FIGURE Applies consistent font, grid, and layout to a figure.
    figure(fig_handle);
    title(title_str, 'FontName', 'Helvetica', 'FontSize', 12);
    grid on;
    set(gca, 'FontName', 'Helvetica', 'FontSize', 10);
    set(fig_handle, 'color', 'w'); % Set background color to white
end

function colors = get_colors()
% GET_COLORS Returns an 8x3 matrix of distinguishable colors (RGB).
% Professional dark-blue/teal/orange palette.
    colors = [
        0.00, 0.20, 0.40;  % 1: Dark Blue
        0.00, 0.50, 0.50;  % 2: Teal
        0.85, 0.33, 0.10;  % 3: Orange
        0.49, 0.18, 0.56;  % 4: Purple
        0.47, 0.67, 0.19;  % 5: Green
        0.64, 0.08, 0.18;  % 6: Red
        0.93, 0.69, 0.13;  % 7: Yellow
        0.30, 0.75, 0.93   % 8: Cyan
    ];
end

function p = styled_plot(ax, x, y, color_idx, line_label)
% STYLED_PLOT Plots data with consistent line width and color from palette.
    axes(ax);
    colors = get_colors();
    idx = mod(color_idx - 1, size(colors, 1)) + 1;
    
    hold on;
    p = plot(x, y, 'Color', colors(idx, :), 'LineWidth', 1.5, 'DisplayName', line_label);
end

function s = styled_stem(ax, x, y, color_idx, line_label)
% STYLED_STEM Creates a stem plot with consistent styling.
    axes(ax);
    colors = get_colors();
    idx = mod(color_idx - 1, size(colors, 1)) + 1;
    
    hold on;
    s = stem(x, y, 'Color', colors(idx, :), 'LineWidth', 1.5, 'DisplayName', line_label);
end

function add_time_labels(ax, fs)
% ADD_TIME_LABELS Adds standard time domain labels to an axis.
    axes(ax);
    xlabel('Time (s)', 'FontName', 'Helvetica', 'FontSize', 11);
    ylabel('Amplitude', 'FontName', 'Helvetica', 'FontSize', 11);
end

function add_freq_labels(ax)
% ADD_FREQ_LABELS Adds standard frequency domain labels to an axis.
    axes(ax);
    xlabel('Frequency (Hz)', 'FontName', 'Helvetica', 'FontSize', 11);
    ylabel('Magnitude (dB)', 'FontName', 'Helvetica', 'FontSize', 11);
end
