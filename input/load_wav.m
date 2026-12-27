function [sig, fs, info] = load_wav(filepath)
% LOAD_WAV Loads a WAV file and returns mono audio signal.
%
% Usage:
%   [sig, fs, info] = load_wav(filepath)
%
% Inputs:
%   filepath - Path to the WAV file.
%
% Outputs:
%   sig  - Audio signal (column vector, averaged to mono if stereo)
%   fs   - Sampling frequency
%   info - Struct containing file metadata

    % Check if file exists
    if ~exist(filepath, 'file')
        error(['File not found: ', filepath]);
    end
    
    try
        % Get file metadata using audioinfo
        raw_info = audioinfo(filepath);
        
        % Load audio data
        [sig, fs] = audioread(filepath);
        
        % Handle stereo to mono conversion
        [num_samples, num_channels] = size(sig);
        if num_channels > 1
            disp(['Converting ', num2str(num_channels), '-channel audio to mono...']);
            sig = mean(sig, 2);
        end
        
        % Ensure column vector
        sig = sig(:);
        
        % Prepare output info struct
        info = struct();
        info.duration = raw_info.Duration;
        info.num_channels = raw_info.NumChannels;
        info.bits_per_sample = raw_info.BitsPerSample;
        info.total_samples = raw_info.TotalSamples;
        info.filepath = filepath;
        
        % Print summary to console
        disp('--- Audio File Loaded Successfully ---');
        disp(['File:             ', filepath]);
        disp(['Sample Rate:      ', num2str(fs), ' Hz']);
        disp(['Duration:         ', num2str(info.duration), ' seconds']);
        disp(['Original Chs:     ', num2str(info.num_channels)]);
        disp(['Bits/Sample:      ', num2str(info.bits_per_sample)]);
        disp('--------------------------------------');
        
    catch err
        error(['Failed to load WAV file. Error: ', err.message]);
    end
end
