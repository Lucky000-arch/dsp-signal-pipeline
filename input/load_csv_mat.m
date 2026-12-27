function [sig, fs] = load_csv_mat(filepath, fs_override)
% LOAD_CSV_MAT Loads an audio/DSP signal from CSV, TXT, DAT or MAT files.
%
% Usage:
%   [sig, fs] = load_csv_mat(filepath)
%   [sig, fs] = load_csv_mat(filepath, fs_override)
%
% Inputs:
%   filepath    - Path to the data file.
%   fs_override - (Optional) Force this sampling rate if not found.
%
% Outputs:
%   sig - Audio/Data signal (column vector)
%   fs  - Sampling frequency

    if nargin < 2
        fs_override = [];
    end

    if ~exist(filepath, 'file')
        error(['File not found: ', filepath]);
    end
    
    [~, ~, ext] = fileparts(filepath);
    ext = lower(ext);
    
    sig = [];
    fs = [];
    
    try
        switch ext
            case {'.csv', '.txt', '.dat'}
                % Load delimted text data
                data = dlmread(filepath);
                [rows, cols] = size(data);
                
                if cols == 1
                    % Single column: assume amplitude only
                    sig = data;
                elseif cols >= 2
                    % Two or more columns: assume col 1 is time, col 2 is amplitude
                    t = data(:, 1);
                    sig = data(:, 2);
                    
                    % Infer sampling rate from time vector (mean difference)
                    if length(t) > 1
                        dt = mean(diff(t));
                        if dt > 0
                            fs = 1 / dt;
                            disp(['Inferred fs = ', num2str(fs), ' Hz from time column.']);
                        end
                    end
                else
                    error('Unsupported text file format. Expected 1 or 2 columns.');
                end
                
            case '.mat'
                % Load MAT file workspace
                mat_data = load(filepath);
                var_names = fieldnames(mat_data);
                
                % Search for signal variable (case-insensitive)
                sig_candidates = {'signal', 'data', 'x', 'y', 'sig'};
                for i = 1:length(var_names)
                    vname = var_names{i};
                    if any(strcmpi(vname, sig_candidates))
                        sig = mat_data.(vname);
                        break;
                    end
                end
                
                if isempty(sig)
                    % Fallback: take the first numeric vector found
                    for i = 1:length(var_names)
                        val = mat_data.(var_names{i});
                        if isnumeric(val) && isvector(val) && length(val) > 1
                            sig = val;
                            disp(['Using variable "', var_names{i}, '" as signal.']);
                            break;
                        end
                    end
                end
                
                % Search for sampling rate variable (case-insensitive)
                fs_candidates = {'fs', 'sample_rate', 'sr'};
                for i = 1:length(var_names)
                    vname = var_names{i};
                    if any(strcmpi(vname, fs_candidates))
                        val = mat_data.(vname);
                        if isnumeric(val) && isscalar(val)
                            fs = val;
                            disp(['Found fs = ', num2str(fs), ' Hz in variable "', vname, '".']);
                            break;
                        end
                    end
                end
                
            otherwise
                error(['Unsupported file extension: ', ext]);
        end
        
        % Validation and fallback
        if isempty(sig)
            error('Could not find valid signal data in the file.');
        end
        
        % Override fs if provided
        if ~isempty(fs_override)
            fs = fs_override;
            disp(['Using overridden fs = ', num2str(fs), ' Hz.']);
        elseif isempty(fs)
            fs = 44100;
            warning('Sample rate (fs) not found. Defaulting to 44100 Hz.');
        end
        
        % Ensure column vector
        sig = sig(:);
        
    catch err
        error(['Failed to load data file. Error: ', err.message]);
    end
end
