function [b, a] = design_filter(type, method, fs, params)
% DESIGN_FILTER Designs a digital filter based on specified parameters.
%
% Usage:
%   [b, a] = design_filter(type, method, fs, params)
%
% Inputs:
%   type   - 'lowpass', 'highpass', 'bandpass', 'bandstop', 'notch', 'fir_custom', 'iir_custom'
%   method - 'butterworth', 'chebyshev1', 'chebyshev2', 'elliptic', 'fir_windowed', 'fir_remez'
%   fs     - Sampling frequency in Hz
%   params - Struct containing filter parameters:
%       .order (filter order, default 4)
%       .fc (cutoff frequency in Hz for LP/HP)
%       .f_low, .f_high (for BP/BS in Hz)
%       .ripple_pass (passband ripple in dB for cheby1/elliptic, default 1)
%       .ripple_stop (stopband attenuation dB for cheby2/elliptic, default 40)
%       .notch_freq (center frequency for notch in Hz)
%       .notch_bw (bandwidth for notch in Hz, default 4)
%       .freq_vector, .mag_vector (for fir_custom)
%       .b_custom, .a_custom (for iir_custom)
%
% Outputs:
%   b, a   - Filter coefficients (numerator and denominator)

    pkg load signal;

    if nargin < 4
        error('Not enough input arguments. Need type, method, fs, and params.');
    end

    % Set default parameters if not provided
    if ~isfield(params, 'order'), params.order = 4; end
    if ~isfield(params, 'ripple_pass'), params.ripple_pass = 1; end
    if ~isfield(params, 'ripple_stop'), params.ripple_stop = 40; end
    if ~isfield(params, 'notch_bw'), params.notch_bw = 4; end

    nyq = fs / 2; % Nyquist frequency

    % Pre-process cutoff frequencies
    if isfield(params, 'fc')
        Wn = params.fc / nyq;
    elseif isfield(params, 'f_low') && isfield(params, 'f_high')
        Wn = [params.f_low, params.f_high] / nyq;
    end

    % Display summary
    fprintf('Designing filter: Type = %s, Method = %s, Order = %d\n', type, method, params.order);
    if exist('Wn', 'var')
        fprintf('Cutoff Frequency (normalized) = %s\n', mat2str(Wn));
    end

    b = [];
    a = [];

    switch lower(type)
        case 'lowpass'
            filter_str = 'low';
        case 'highpass'
            filter_str = 'high';
        case 'bandpass'
            filter_str = 'bandpass';
        case 'bandstop'
            filter_str = 'stop';
        case 'notch'
            % Notch filter uses a specific method from signal package
            w0 = params.notch_freq / nyq;
            bw = params.notch_bw / nyq;
            fprintf('Designing Notch Filter: Center = %.2f Hz, BW = %.2f Hz\n', params.notch_freq, params.notch_bw);
            [b, a] = pei_tseng_notch(w0, bw);
            return;
        case 'fir_custom'
            % Custom FIR design using fir2
            fprintf('Designing Custom FIR Filter.\n');
            b = fir2(params.order, params.freq_vector, params.mag_vector);
            a = 1;
            return;
        case 'iir_custom'
            % Custom IIR passthrough
            fprintf('Passing through Custom IIR Coefficients.\n');
            b = params.b_custom;
            a = params.a_custom;
            return;
        otherwise
            error('Unknown filter type: %s', type);
    end

    switch lower(method)
        case 'butterworth'
            [b, a] = butter(params.order, Wn, filter_str);
        case 'chebyshev1'
            [b, a] = cheby1(params.order, params.ripple_pass, Wn, filter_str);
        case 'chebyshev2'
            [b, a] = cheby2(params.order, params.ripple_stop, Wn, filter_str);
        case 'elliptic'
            [b, a] = ellip(params.order, params.ripple_pass, params.ripple_stop, Wn, filter_str);
        case 'fir_windowed'
            % using fir1
            b = fir1(params.order, Wn, filter_str);
            a = 1;
        case 'fir_remez'
            % Using remez for Parks-McClellan optimal equiripple FIR filter design
            error('fir_remez requires explicit frequency and magnitude band definition, use fir_custom.');
        otherwise
            error('Unknown filter method: %s', method);
    end
end
