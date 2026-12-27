function setup_packages()
% SETUP_PACKAGES Checks for required GNU Octave packages and loads them.
% Installs from Octave Forge if they are missing.

    disp('Checking and loading required packages...');
    pkg_list = {'signal', 'control'};
    
    for i = 1:length(pkg_list)
        p = pkg_list{i};
        try
            % Attempt to load the package
            pkg('load', p);
            disp(['Successfully loaded package: ', p]);
        catch
            disp(['Package "', p, '" not found or failed to load. Attempting to install from Forge...']);
            try
                % Attempt to install the package from Octave Forge
                pkg('install', '-forge', p);
                % Try loading again after installation
                pkg('load', p);
                disp(['Successfully installed and loaded package: ', p]);
            catch err
                warning(['Failed to install/load package: ', p, '. Error: ', err.message]);
            end
        end
    end
    
    disp('Octave version and packages information:');
    ver
end
