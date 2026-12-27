function [sig, t, fs] = generate_synthetic(type, fs, duration, freq, params)
% GENERATE_SYNTHETIC Generates synthetic test signals for DSP pipeline.
%
% Usage:
%   [sig, t, fs] = generate_synthetic(type, fs, duration, freq, params)
%
% Inputs:
%   type     - String indicating signal type ('sine', 'square', 'triangle', 
%              'sawtooth', 'white_noise', 'pink_noise', 'chirp', 'am', 'fm')
%   fs       - Sampling frequency (default: 44100)
%   duration - Signal duration in seconds (default: 1)
%   freq     - Fundamental frequency in Hz (default: 440)
%   params   - Struct containing specific parameters for the signal type.
%              Supports params.add_noise (boolean) and params.noise_snr (dB).
%
% Outputs:
%   sig - Generated signal (column vector)
%   t   - Time vector
%   fs  - Sampling frequency used

    % Ensure signal package is loaded for advanced functions
    pkg load signal;

    % Set defaults
    if nargin < 2 || isempty(fs), fs = 44100; end
    if nargin < 3 || isempty(duration), duration = 1; end
    if nargin < 4 || isempty(freq), freq = 440; end
    if nargin < 5 || isempty(params), params = struct(); end
    
    % Time vector
    t = (0:1/fs:duration-1/fs)';
    
    % Generate signal based on type
    switch lower(type)
        case 'sine'
            % Sinusoidal wave
            amp = get_param(params, 'amplitude', 1);
            phase = get_param(params, 'phase', 0);
            sig = amp * sin(2*pi*freq*t + phase);
            
        case 'square'
            % Square wave
            duty = get_param(params, 'duty', 50);
            sig = square(2*pi*freq*t, duty);
            
        case 'triangle'
            % Triangle wave
            sig = sawtooth(2*pi*freq*t, 0.5);
            
        case 'sawtooth'
            % Sawtooth wave
            sig = sawtooth(2*pi*freq*t);
            
        case 'white_noise'
            % Gaussian white noise
            amp = get_param(params, 'amplitude', 1);
            sig = amp * randn(size(t));
            
        case 'pink_noise'
            % Pink noise using Voss-McCartney approximation
            amp = get_param(params, 'amplitude', 1);
            N = length(t);
            num_rows = 16;
            array = randn(num_rows, ceil(N/2));
            array(1,:) = repmat(randn(1, 1), 1, ceil(N/2)); % Simplistic pink approximation
            sig_pink = filter([1], [1 -0.99], randn(size(t))); % Simple 1/f filter approx
            sig_pink = sig_pink / max(abs(sig_pink)); % Normalize
            sig = amp * sig_pink;
            
        case 'chirp'
            % Frequency swept signal
            end_freq = get_param(params, 'end_freq', freq*2);
            method = get_param(params, 'method', 'linear');
            sig = chirp(t, freq, duration, end_freq, method);
            
        case 'am'
            % Amplitude Modulation
            mod_depth = get_param(params, 'mod_depth', 0.5);
            mod_freq = get_param(params, 'mod_freq', 5);
            sig = (1 + mod_depth * cos(2*pi*mod_freq*t)) .* cos(2*pi*freq*t);
            
        case 'fm'
            % Frequency Modulation
            beta = get_param(params, 'beta', 2);
            mod_freq = get_param(params, 'mod_freq', 5);
            sig = cos(2*pi*freq*t + beta * sin(2*pi*mod_freq*t));
            
        otherwise
            error(['Unsupported signal type: ', type]);
    end
    
    % Ensure column vector
    sig = sig(:);
    
    % Add white noise if requested
    add_noise = get_param(params, 'add_noise', false);
    if add_noise
        snr_db = get_param(params, 'noise_snr', 20);
        sig_power = sum(sig.^2) / length(sig);
        noise_power = sig_power / (10^(snr_db/10));
        noise = sqrt(noise_power) * randn(size(sig));
        sig = sig + noise;
    end
end

% Helper function to safely get parameter from struct
function val = get_param(p, field, default_val)
    if isfield(p, field)
        val = p.(field);
    else
        val = default_val;
    end
end
