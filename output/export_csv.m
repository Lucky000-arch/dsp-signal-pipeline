function export_csv(time_vec, signals, headers, filepath)
% EXPORT_CSV Exports signals to a CSV file.
%
% Usage:
%   export_csv(time_vec, signals, headers, filepath)

    if nargin < 4
        error('Requires time_vec, signals, headers, and filepath.');
    end

    [out_dir, ~, ~] = fileparts(filepath);
    if ~isempty(out_dir) && ~exist(out_dir, 'dir')
        mkdir(out_dir);
    end

    time_vec = time_vec(:);
    
    if size(signals, 1) ~= length(time_vec)
        if size(signals, 2) == length(time_vec)
            signals = signals';
        else
            error('Dimension mismatch between time_vec and signals.');
        end
    end

    try
        fid = fopen(filepath, 'w');
        if fid == -1
            error('Could not open file for writing.');
        end
        
        % Write headers
        for i = 1:length(headers)
            fprintf(fid, '%s', headers{i});
            if i < length(headers)
                fprintf(fid, ',');
            else
                fprintf(fid, '\n');
            end
        end
        fclose(fid);

        % Append data
        data_matrix = [time_vec, signals];
        dlmwrite(filepath, data_matrix, '-append', 'delimiter', ',', 'precision', '%.8f');
        
        fprintf('Successfully exported CSV to %s (Rows: %d, Cols: %d)\n', filepath, size(data_matrix, 1), size(data_matrix, 2));
    catch ME
        error('Failed to export CSV: %s', ME.message);
    end
end
