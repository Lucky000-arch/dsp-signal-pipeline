function export_plots(fig_handles, output_dir, format)
% EXPORT_PLOTS Exports figures to PNG and/or PDF formats.
%
% Usage:
%   export_plots(fig_handles, output_dir, format)

    if nargin < 3
        format = 'both';
    end
    if nargin < 2
        output_dir = '.';
    end
    if nargin < 1 || isempty(fig_handles)
        fig_handles = get(0, 'Children');
    end

    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end

    for i = 1:length(fig_handles)
        fig = fig_handles(i);
        fig_name = get(fig, 'Name');
        if isempty(fig_name)
            fig_name = sprintf('Figure_%d', fig);
        end
        % Sanitize filename
        fig_name = regexprep(fig_name, '[^a-zA-Z0-9_-]', '_');
        
        try
            if strcmpi(format, 'png') || strcmpi(format, 'both')
                out_path = fullfile(output_dir, [fig_name, '.png']);
                print(fig, out_path, '-dpng', '-r300');
                fprintf('Exported PNG: %s\n', out_path);
            end
            
            if strcmpi(format, 'pdf') || strcmpi(format, 'both')
                out_path = fullfile(output_dir, [fig_name, '.pdf']);
                set(fig, 'PaperPositionMode', 'auto');
                print(fig, out_path, '-dpdf');
                fprintf('Exported PDF: %s\n', out_path);
            end
        catch ME
            fprintf('Failed to export figure %d: %s\n', fig, ME.message);
        end
    end
end
