function filtered = apply_filter(b, a, signal, method)
% APPLY_FILTER Applies a digital filter to a signal.
%
% Usage:
%   filtered = apply_filter(b, a, signal, method)
%
% Inputs:
%   b, a   - Filter coefficients
%   signal - Input signal vector
%   method - 'filtfilt' (default, zero-phase) or 'filter' (causal)
%
% Outputs:
%   filtered - The filtered signal vector (column)

    if nargin < 4
        method = 'filtfilt'; % default
    end

    % Handle FIR case
    if isempty(a) || (isscalar(a) && a == 1)
        a = 1;
    end

    % Ensure input is column vector
    signal = signal(:);

    rms_in = sqrt(mean(signal.^2));

    try
        if strcmpi(method, 'filter')
            filtered = filter(b, a, signal);
        else
            filtered = filtfilt(b, a, signal);
        end
    catch ME
        error('Error applying filter: %s', ME.message);
    end
    
    % Ensure output is column vector
    filtered = filtered(:);

    % Normalize if exceeding [-1, 1] range
    max_val = max(abs(filtered));
    if max_val > 1.0
        filtered = filtered / max_val;
    end

    rms_out = sqrt(mean(filtered.^2));

    fprintf('Filtering Summary: Method = %s, RMS In = %.4f, RMS Out = %.4f\n', method, rms_in, rms_out);
end
