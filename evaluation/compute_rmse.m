function [rmse_val, nrmse_val] = compute_rmse(clean, filtered)
% COMPUTE_RMSE Calculates Root Mean Square Error (RMSE) and Normalized RMSE.
%
% Usage:
%   [rmse_val, nrmse_val] = compute_rmse(clean, filtered)

    if nargin < 2
        error('Requires two inputs: clean signal and filtered signal.');
    end

    % Ensure column vectors
    clean = clean(:);
    filtered = filtered(:);

    % Handle length mismatch
    len = min(length(clean), length(filtered));
    clean = clean(1:len);
    filtered = filtered(1:len);

    % Calculate RMSE
    rmse_val = sqrt(mean((clean - filtered).^2));

    % Calculate NRMSE
    range_val = max(clean) - min(clean);
    if range_val == 0
        nrmse_val = 0; % Avoid division by zero
    else
        nrmse_val = rmse_val / range_val;
    end

    fprintf('Computed RMSE: %.6f\n', rmse_val);
    fprintf('Computed NRMSE: %.6f\n', nrmse_val);
end
