function export_wav(signal, fs, filepath)
% EXPORT_WAV Exports a signal to a WAV file.
%
% Usage:
%   export_wav(signal, fs, filepath)

    if nargin < 3
        error('Requires signal, fs, and filepath inputs.');
    end

    [out_dir, ~, ~] = fileparts(filepath);
    if ~isempty(out_dir) && ~exist(out_dir, 'dir')
        mkdir(out_dir);
    end

    % Normalize to prevent clipping
    max_val = max(abs(signal));
    if max_val > 0.99
        signal = signal * (0.99 / max_val);
    end

    try
        audiowrite(filepath, signal, fs);
        dur = length(signal) / fs;
        fprintf('Successfully exported WAV file: %s (Duration: %.2f s)\n', filepath, dur);
    catch ME
        error('Failed to write WAV file: %s', ME.message);
    end
end
