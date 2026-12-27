%% ========================================================================
%  MAIN DSP SIGNAL PROCESSING PIPELINE
%  ========================================================================
%  Interactive command-line driver for the complete DSP workflow.
%  Supports signal generation/loading, analysis, filtering, evaluation,
%  and multi-format export.
%
%  Usage:
%    >> main_dsp_pipeline
%
%  Requirements:
%    - GNU Octave >= 6.0
%    - signal package (auto-installed on first run)
%
%  Author:  Ms Lab Project
%  Date:    September 2026
%  ========================================================================

function main_dsp_pipeline()

  %% --- Setup ---
  % Add all subdirectories to the path
  script_dir = fileparts(mfilename('fullpath'));
  if isempty(script_dir)
    script_dir = pwd();
  end
  addpath(genpath(script_dir));

  % Ensure required packages are installed and loaded
  setup_packages();

  % Create output directories
  results_dir = fullfile(script_dir, 'results');
  dirs_to_create = {results_dir, ...
                    fullfile(results_dir, 'filtered'), ...
                    fullfile(results_dir, 'plots'), ...
                    fullfile(results_dir, 'data'), ...
                    fullfile(script_dir, 'data')};
  for i = 1:length(dirs_to_create)
    if ~exist(dirs_to_create{i}, 'dir')
      mkdir(dirs_to_create{i});
    end
  end

  %% --- Initialize Workspace State ---
  ws = struct();
  ws.signal       = [];       % Current working signal
  ws.clean        = [];       % Clean reference (if available)
  ws.filtered     = [];       % Filtered output signal
  ws.t            = [];       % Time vector
  ws.fs           = 44100;    % Sample rate
  ws.b            = [];       % Filter numerator coefficients
  ws.a            = [];       % Filter denominator coefficients
  ws.signal_name  = 'none';   % Description of current signal
  ws.fig_count    = 0;        % Figure counter
  ws.results_dir  = results_dir;
  ws.script_dir   = script_dir;

  %% --- Main Menu Loop ---
  running = true;
  while running
    print_banner(ws);
    choice = get_menu_choice();

    switch choice
      case 1
        ws = menu_generate_synthetic(ws);
      case 2
        ws = menu_load_wav(ws);
      case 3
        ws = menu_load_csv_mat(ws);
      case 4
        ws = menu_time_domain(ws);
      case 5
        ws = menu_fft(ws);
      case 6
        ws = menu_frequency(ws);
      case 7
        ws = menu_noise(ws);
      case 8
        ws = menu_design_filter(ws);
      case 9
        ws = menu_apply_filter(ws);
      case 10
        ws = menu_filter_response(ws);
      case 11
        ws = menu_play_original(ws);
      case 12
        ws = menu_play_filtered(ws);
      case 13
        ws = menu_compare(ws);
      case 14
        ws = menu_metrics(ws);
      case 15
        ws = menu_export_wav(ws);
      case 16
        ws = menu_export_csv(ws);
      case 17
        ws = menu_export_plots(ws);
      case 18
        ws = menu_full_pipeline(ws);
      case 0
        running = false;
        fprintf('\n  Goodbye! All figures remain open.\n\n');
      otherwise
        fprintf('\n  [!] Invalid choice. Please try again.\n');
    end
  end

end  % main_dsp_pipeline


%% ========================================================================
%  BANNER & MENU
%  ========================================================================

function print_banner(ws)
  fprintf('\n');
  fprintf('  ╔══════════════════════════════════════════════════════╗\n');
  fprintf('  ║       DSP SIGNAL PROCESSING PIPELINE                ║\n');
  fprintf('  ║       GNU Octave Edition                            ║\n');
  fprintf('  ╠══════════════════════════════════════════════════════╣\n');
  fprintf('  ║  Signal: %-42s ║\n', ws.signal_name);
  if ~isempty(ws.signal)
    dur = length(ws.signal) / ws.fs;
    fprintf('  ║  Fs: %d Hz | Duration: %.3f s | Samples: %d    \n', ...
            ws.fs, dur, length(ws.signal));
  end
  if ~isempty(ws.b)
    fprintf('  ║  Filter: loaded (order %d)                         \n', ...
            max(length(ws.b), length(ws.a)) - 1);
  end
  if ~isempty(ws.filtered)
    fprintf('  ║  Filtered signal: ready                            \n');
  end
  fprintf('  ╠══════════════════════════════════════════════════════╣\n');
  fprintf('  ║  INPUT                                              ║\n');
  fprintf('  ║   [1]  Generate Synthetic Signal                    ║\n');
  fprintf('  ║   [2]  Load WAV File                                ║\n');
  fprintf('  ║   [3]  Load CSV/MAT File                            ║\n');
  fprintf('  ╠══════════════════════════════════════════════════════╣\n');
  fprintf('  ║  ANALYSIS                                           ║\n');
  fprintf('  ║   [4]  Time Domain Analysis                         ║\n');
  fprintf('  ║   [5]  FFT Analysis                                 ║\n');
  fprintf('  ║   [6]  Frequency Analysis (Peaks & Spectrogram)     ║\n');
  fprintf('  ║   [7]  Noise Analysis                               ║\n');
  fprintf('  ╠══════════════════════════════════════════════════════╣\n');
  fprintf('  ║  FILTERING                                          ║\n');
  fprintf('  ║   [8]  Design Filter                                ║\n');
  fprintf('  ║   [9]  Apply Filter                                 ║\n');
  fprintf('  ║  [10]  View Filter Response                         ║\n');
  fprintf('  ╠══════════════════════════════════════════════════════╣\n');
  fprintf('  ║  OUTPUT & EVALUATION                                ║\n');
  fprintf('  ║  [11]  Play Audio (Original)                        ║\n');
  fprintf('  ║  [12]  Play Audio (Filtered)                        ║\n');
  fprintf('  ║  [13]  Compare Signals                              ║\n');
  fprintf('  ║  [14]  Performance Metrics (SNR / RMSE)             ║\n');
  fprintf('  ╠══════════════════════════════════════════════════════╣\n');
  fprintf('  ║  EXPORT                                             ║\n');
  fprintf('  ║  [15]  Export WAV                                   ║\n');
  fprintf('  ║  [16]  Export CSV                                   ║\n');
  fprintf('  ║  [17]  Export Plots (PNG/PDF)                       ║\n');
  fprintf('  ╠══════════════════════════════════════════════════════╣\n');
  fprintf('  ║  [18]  >>> Run Full Pipeline (Automated) <<<        ║\n');
  fprintf('  ║   [0]  Exit                                         ║\n');
  fprintf('  ╚══════════════════════════════════════════════════════╝\n');
end

function choice = get_menu_choice()
  choice = input('\n  Enter choice [0-18]: ');
  if isempty(choice)
    choice = -1;
  end
end


%% ========================================================================
%  MENU HANDLERS — INPUT
%  ========================================================================

function ws = menu_generate_synthetic(ws)
  fprintf('\n  ── Synthetic Signal Generator ──\n');
  fprintf('  Signal types:\n');
  fprintf('    1) Sine         2) Square       3) Triangle\n');
  fprintf('    4) Sawtooth     5) White Noise   6) Pink Noise\n');
  fprintf('    7) Chirp        8) AM Modulated  9) FM Modulated\n');
  type_map = {'sine', 'square', 'triangle', 'sawtooth', ...
              'white_noise', 'pink_noise', 'chirp', 'am', 'fm'};

  idx = input('  Select type [1-9]: ');
  if isempty(idx) || idx < 1 || idx > 9
    fprintf('  [!] Invalid selection.\n');
    return;
  end
  sig_type = type_map{idx};

  fs       = input(sprintf('  Sample rate (Hz) [%d]: ', ws.fs));
  if isempty(fs), fs = ws.fs; end

  duration = input('  Duration (seconds) [1.0]: ');
  if isempty(duration), duration = 1.0; end

  freq = 440;
  if ~ismember(sig_type, {'white_noise', 'pink_noise'})
    freq = input('  Frequency (Hz) [440]: ');
    if isempty(freq), freq = 440; end
  end

  % Build params struct
  params = struct();
  switch sig_type
    case 'square'
      duty = input('  Duty cycle (%) [50]: ');
      if isempty(duty), duty = 50; end
      params.duty = duty;
    case 'chirp'
      end_freq = input('  End frequency (Hz) [2000]: ');
      if isempty(end_freq), end_freq = 2000; end
      params.end_freq = end_freq;
      method = input('  Chirp method (linear/quadratic/logarithmic) [linear]: ', 's');
      if isempty(method), method = 'linear'; end
      params.method = method;
    case 'am'
      params.mod_freq = input('  Modulation frequency (Hz) [5]: ');
      if isempty(params.mod_freq), params.mod_freq = 5; end
      params.mod_depth = input('  Modulation depth (0-1) [0.8]: ');
      if isempty(params.mod_depth), params.mod_depth = 0.8; end
    case 'fm'
      params.mod_freq = input('  Modulation frequency (Hz) [5]: ');
      if isempty(params.mod_freq), params.mod_freq = 5; end
      params.beta = input('  Modulation index beta [5]: ');
      if isempty(params.beta), params.beta = 5; end
  end

  % Option to add noise
  add_noise = input('  Add noise? (y/n) [n]: ', 's');
  if strcmpi(add_noise, 'y')
    params.add_noise = true;
    params.noise_snr = input('  Target SNR (dB) [20]: ');
    if isempty(params.noise_snr), params.noise_snr = 20; end
  end

  % Generate the signal
  try
    [ws.signal, ws.t, ws.fs] = generate_synthetic(sig_type, fs, duration, freq, params);

    % If noise was added, keep the clean version
    if isfield(params, 'add_noise') && params.add_noise
      params_clean = params;
      params_clean.add_noise = false;
      [ws.clean, ~, ~] = generate_synthetic(sig_type, fs, duration, freq, params_clean);
    else
      ws.clean = [];
    end

    ws.filtered = [];
    ws.signal_name = sprintf('%s (%.0fHz, %.1fs)', sig_type, freq, duration);
    fprintf('\n  [OK] Generated %s signal: %d samples at %d Hz\n', ...
            sig_type, length(ws.signal), ws.fs);
  catch e
    fprintf('  [ERROR] %s\n', e.message);
  end
end


function ws = menu_load_wav(ws)
  fprintf('\n  ── Load WAV File ──\n');
  filepath = input('  File path (or filename in data/ folder): ', 's');

  % Check if it's a relative path, look in data/ folder
  if ~exist(filepath, 'file')
    alt_path = fullfile(ws.script_dir, 'data', filepath);
    if exist(alt_path, 'file')
      filepath = alt_path;
    end
  end

  try
    [ws.signal, ws.fs, info] = load_wav(filepath);
    ws.t = (0:length(ws.signal)-1)' / ws.fs;
    ws.clean = [];
    ws.filtered = [];
    [~, name, ~] = fileparts(filepath);
    ws.signal_name = sprintf('WAV: %s (%.1fs)', name, info.duration);
    fprintf('\n  [OK] Loaded WAV file successfully.\n');
  catch e
    fprintf('  [ERROR] %s\n', e.message);
  end
end


function ws = menu_load_csv_mat(ws)
  fprintf('\n  ── Load CSV/MAT File ──\n');
  filepath = input('  File path (or filename in data/ folder): ', 's');

  if ~exist(filepath, 'file')
    alt_path = fullfile(ws.script_dir, 'data', filepath);
    if exist(alt_path, 'file')
      filepath = alt_path;
    end
  end

  fs_override = input(sprintf('  Sample rate override (Hz) [auto-detect]: '));

  try
    if isempty(fs_override)
      [ws.signal, ws.fs] = load_csv_mat(filepath);
    else
      [ws.signal, ws.fs] = load_csv_mat(filepath, fs_override);
    end
    ws.t = (0:length(ws.signal)-1)' / ws.fs;
    ws.clean = [];
    ws.filtered = [];
    [~, name, ext] = fileparts(filepath);
    ws.signal_name = sprintf('%s: %s (%d samples)', upper(ext(2:end)), name, length(ws.signal));
    fprintf('\n  [OK] Loaded file successfully.\n');
  catch e
    fprintf('  [ERROR] %s\n', e.message);
  end
end


%% ========================================================================
%  MENU HANDLERS — ANALYSIS
%  ========================================================================

function ws = menu_time_domain(ws)
  if isempty(ws.signal)
    fprintf('\n  [!] No signal loaded. Use options 1-3 first.\n');
    return;
  end
  ws.fig_count = ws.fig_count + 1;
  fprintf('\n  ── Time Domain Analysis ──\n');
  stats = time_domain_analysis(ws.signal, ws.fs, ws.fig_count);
  fprintf('\n  [OK] Time domain analysis complete. See Figure %d.\n', ws.fig_count);
end


function ws = menu_fft(ws)
  if isempty(ws.signal)
    fprintf('\n  [!] No signal loaded. Use options 1-3 first.\n');
    return;
  end
  ws.fig_count = ws.fig_count + 1;
  fprintf('\n  ── FFT Analysis ──\n');
  [f, mag, ph] = fft_analysis(ws.signal, ws.fs, ws.fig_count);
  fprintf('\n  [OK] FFT analysis complete. See Figure %d.\n', ws.fig_count);
end


function ws = menu_frequency(ws)
  if isempty(ws.signal)
    fprintf('\n  [!] No signal loaded. Use options 1-3 first.\n');
    return;
  end
  ws.fig_count = ws.fig_count + 1;
  fprintf('\n  ── Frequency Analysis ──\n');
  freq_info = frequency_analysis(ws.signal, ws.fs, ws.fig_count);
  fprintf('\n  [OK] Frequency analysis complete. See Figure %d.\n', ws.fig_count);
end


function ws = menu_noise(ws)
  if isempty(ws.signal)
    fprintf('\n  [!] No signal loaded. Use options 1-3 first.\n');
    return;
  end
  ws.fig_count = ws.fig_count + 1;
  fprintf('\n  ── Noise Analysis ──\n');
  noise_info = noise_analysis(ws.signal, ws.fs, ws.fig_count);
  fprintf('\n  [OK] Noise analysis complete. See Figure %d.\n', ws.fig_count);
end


%% ========================================================================
%  MENU HANDLERS — FILTERING
%  ========================================================================

function ws = menu_design_filter(ws)
  fprintf('\n  ── Filter Design ──\n');
  fprintf('  Filter types:\n');
  fprintf('    1) Low-pass      2) High-pass     3) Band-pass\n');
  fprintf('    4) Band-stop     5) Notch         6) Custom FIR\n');
  fprintf('    7) Custom IIR\n');
  type_map = {'lowpass', 'highpass', 'bandpass', 'bandstop', ...
              'notch', 'fir_custom', 'iir_custom'};

  idx = input('  Select filter type [1-7]: ');
  if isempty(idx) || idx < 1 || idx > 7
    fprintf('  [!] Invalid selection.\n');
    return;
  end
  filt_type = type_map{idx};

  % Design method (for standard types)
  method = 'butterworth';
  if idx <= 4
    fprintf('\n  Design methods:\n');
    fprintf('    1) Butterworth    2) Chebyshev I    3) Chebyshev II\n');
    fprintf('    4) Elliptic       5) FIR Windowed\n');
    method_map = {'butterworth', 'chebyshev1', 'chebyshev2', 'elliptic', 'fir_windowed'};
    midx = input('  Select method [1-5]: ');
    if isempty(midx) || midx < 1 || midx > 5
      fprintf('  [!] Invalid method. Using Butterworth.\n');
      midx = 1;
    end
    method = method_map{midx};
  end

  % Build params
  params = struct();

  switch filt_type
    case {'lowpass', 'highpass'}
      params.fc = input('  Cutoff frequency (Hz): ');
      if isempty(params.fc)
        fprintf('  [!] Cutoff frequency required.\n');
        return;
      end
      params.order = input('  Filter order [4]: ');
      if isempty(params.order), params.order = 4; end

    case {'bandpass', 'bandstop'}
      params.f_low = input('  Lower frequency (Hz): ');
      params.f_high = input('  Upper frequency (Hz): ');
      if isempty(params.f_low) || isempty(params.f_high)
        fprintf('  [!] Both frequencies required.\n');
        return;
      end
      params.order = input('  Filter order [4]: ');
      if isempty(params.order), params.order = 4; end

    case 'notch'
      params.notch_freq = input('  Notch frequency (Hz) [50]: ');
      if isempty(params.notch_freq), params.notch_freq = 50; end
      params.notch_bw = input('  Bandwidth (Hz) [4]: ');
      if isempty(params.notch_bw), params.notch_bw = 4; end

    case 'fir_custom'
      fprintf('  Enter normalized frequency points (0 to 1, e.g. [0 0.2 0.3 1]):\n');
      params.freq_vector = input('    freq_vector: ');
      fprintf('  Enter magnitude at each point (e.g. [1 1 0 0]):\n');
      params.mag_vector = input('    mag_vector: ');
      params.order = input('  FIR order [50]: ');
      if isempty(params.order), params.order = 50; end

    case 'iir_custom'
      fprintf('  Enter numerator coefficients b (e.g. [1 -2 1]):\n');
      params.b_custom = input('    b: ');
      fprintf('  Enter denominator coefficients a (e.g. [1 -1.8 0.81]):\n');
      params.a_custom = input('    a: ');
  end

  % Ripple params for Chebyshev / Elliptic
  if ismember(method, {'chebyshev1', 'elliptic'})
    params.ripple_pass = input('  Passband ripple (dB) [1]: ');
    if isempty(params.ripple_pass), params.ripple_pass = 1; end
  end
  if ismember(method, {'chebyshev2', 'elliptic'})
    params.ripple_stop = input('  Stopband attenuation (dB) [40]: ');
    if isempty(params.ripple_stop), params.ripple_stop = 40; end
  end

  try
    [ws.b, ws.a] = design_filter(filt_type, method, ws.fs, params);
    ws.filtered = [];  % Reset filtered signal since filter changed
    fprintf('\n  [OK] Filter designed successfully.\n');
  catch e
    fprintf('  [ERROR] %s\n', e.message);
  end
end


function ws = menu_apply_filter(ws)
  if isempty(ws.signal)
    fprintf('\n  [!] No signal loaded. Use options 1-3 first.\n');
    return;
  end
  if isempty(ws.b)
    fprintf('\n  [!] No filter designed. Use option 8 first.\n');
    return;
  end

  fprintf('\n  ── Apply Filter ──\n');
  fprintf('  Filtering methods:\n');
  fprintf('    1) filtfilt (zero-phase, recommended)\n');
  fprintf('    2) filter   (causal, introduces phase delay)\n');
  midx = input('  Select method [1]: ');
  if isempty(midx) || midx == 1
    filt_method = 'filtfilt';
  else
    filt_method = 'filter';
  end

  try
    ws.filtered = apply_filter(ws.b, ws.a, ws.signal, filt_method);
    fprintf('\n  [OK] Filter applied using %s. Filtered signal ready.\n', filt_method);
  catch e
    fprintf('  [ERROR] %s\n', e.message);
  end
end


function ws = menu_filter_response(ws)
  if isempty(ws.b)
    fprintf('\n  [!] No filter designed. Use option 8 first.\n');
    return;
  end
  ws.fig_count = ws.fig_count + 1;
  fprintf('\n  ── Filter Response ──\n');
  filter_response(ws.b, ws.a, ws.fs, ws.fig_count);
  fprintf('\n  [OK] Filter response plotted. See Figure %d.\n', ws.fig_count);
end


%% ========================================================================
%  MENU HANDLERS — PLAYBACK
%  ========================================================================

function ws = menu_play_original(ws)
  if isempty(ws.signal)
    fprintf('\n  [!] No signal loaded.\n');
    return;
  end
  fprintf('\n  Playing original signal...\n');
  try
    soundsc(ws.signal, ws.fs);
    fprintf('  [OK] Playback started. Duration: %.2f s\n', length(ws.signal)/ws.fs);
  catch e
    fprintf('  [ERROR] Audio playback not supported: %s\n', e.message);
    fprintf('  Tip: Export to WAV (option 15) and play externally.\n');
  end
end


function ws = menu_play_filtered(ws)
  if isempty(ws.filtered)
    fprintf('\n  [!] No filtered signal. Use option 9 first.\n');
    return;
  end
  fprintf('\n  Playing filtered signal...\n');
  try
    soundsc(ws.filtered, ws.fs);
    fprintf('  [OK] Playback started. Duration: %.2f s\n', length(ws.filtered)/ws.fs);
  catch e
    fprintf('  [ERROR] Audio playback not supported: %s\n', e.message);
    fprintf('  Tip: Export to WAV (option 15) and play externally.\n');
  end
end


%% ========================================================================
%  MENU HANDLERS — EVALUATION
%  ========================================================================

function ws = menu_compare(ws)
  if isempty(ws.signal)
    fprintf('\n  [!] No signal loaded.\n');
    return;
  end
  if isempty(ws.filtered)
    fprintf('\n  [!] No filtered signal. Use option 9 first.\n');
    return;
  end

  ws.fig_count = ws.fig_count + 1;
  fprintf('\n  ── Signal Comparison ──\n');

  clean_ref = ws.clean;
  if isempty(clean_ref)
    fprintf('  Note: No clean reference available. Some metrics will be skipped.\n');
  end

  try
    metrics = compare_signals(ws.signal, ws.filtered, clean_ref, ws.fs, ws.fig_count);
    fprintf('\n  [OK] Comparison complete. See Figure %d.\n', ws.fig_count);
  catch e
    fprintf('  [ERROR] %s\n', e.message);
  end
end


function ws = menu_metrics(ws)
  if isempty(ws.filtered)
    fprintf('\n  [!] No filtered signal. Use option 9 first.\n');
    return;
  end

  fprintf('\n  ── Performance Metrics ──\n');
  fprintf('  ┌─────────────────────────────────────────┐\n');

  % RMS levels
  rms_orig = sqrt(mean(ws.signal.^2));
  rms_filt = sqrt(mean(ws.filtered.^2));
  fprintf('  │ RMS (Original) :  %.6f              \n', rms_orig);
  fprintf('  │ RMS (Filtered) :  %.6f              \n', rms_filt);

  if ~isempty(ws.clean)
    % SNR
    snr_before = compute_snr(ws.clean, ws.signal);
    snr_after  = compute_snr(ws.clean, ws.filtered);
    fprintf('  │ SNR (Before)   :  %.2f dB              \n', snr_before);
    fprintf('  │ SNR (After)    :  %.2f dB              \n', snr_after);
    fprintf('  │ SNR Improvement:  %.2f dB              \n', snr_after - snr_before);

    % RMSE
    [rmse_val, nrmse_val] = compute_rmse(ws.clean, ws.filtered);
    fprintf('  │ RMSE           :  %.6f              \n', rmse_val);
    fprintf('  │ NRMSE          :  %.6f              \n', nrmse_val);

    % Correlation
    min_len = min(length(ws.clean), length(ws.filtered));
    r = corr(ws.clean(1:min_len), ws.filtered(1:min_len));
    fprintf('  │ Correlation    :  %.6f              \n', r);
  else
    fprintf('  │ (No clean reference — SNR/RMSE unavailable) \n');
  end

  fprintf('  └─────────────────────────────────────────┘\n');
end


%% ========================================================================
%  MENU HANDLERS — EXPORT
%  ========================================================================

function ws = menu_export_wav(ws)
  fprintf('\n  ── Export WAV ──\n');
  fprintf('  Export which signal?\n');
  fprintf('    1) Original     2) Filtered     3) Both\n');
  idx = input('  Select [1-3]: ');
  if isempty(idx), idx = 3; end

  try
    if idx == 1 || idx == 3
      if ~isempty(ws.signal)
        fpath = fullfile(ws.results_dir, 'filtered', 'original_signal.wav');
        export_wav(ws.signal, ws.fs, fpath);
      end
    end
    if idx == 2 || idx == 3
      if ~isempty(ws.filtered)
        fpath = fullfile(ws.results_dir, 'filtered', 'filtered_signal.wav');
        export_wav(ws.filtered, ws.fs, fpath);
      else
        fprintf('  [!] No filtered signal available.\n');
      end
    end
  catch e
    fprintf('  [ERROR] %s\n', e.message);
  end
end


function ws = menu_export_csv(ws)
  fprintf('\n  ── Export CSV ──\n');

  try
    t_vec = ws.t;
    if isempty(t_vec)
      t_vec = (0:length(ws.signal)-1)' / ws.fs;
    end

    % Build data matrix and headers
    data = ws.signal(:);
    headers = {'Time_s', 'Original'};

    if ~isempty(ws.filtered)
      min_len = min(length(data), length(ws.filtered));
      t_vec = t_vec(1:min_len);
      data = [data(1:min_len), ws.filtered(1:min_len)];
      headers{end+1} = 'Filtered';
    end

    if ~isempty(ws.clean)
      min_len = min(size(data, 1), length(ws.clean));
      t_vec = t_vec(1:min_len);
      data = [data(1:min_len, :), ws.clean(1:min_len)];
      headers{end+1} = 'Clean';
    end

    fpath = fullfile(ws.results_dir, 'data', 'signal_data.csv');
    export_csv(t_vec, data, headers, fpath);
  catch e
    fprintf('  [ERROR] %s\n', e.message);
  end
end


function ws = menu_export_plots(ws)
  fprintf('\n  ── Export Plots ──\n');
  fprintf('  Format:\n');
  fprintf('    1) PNG only    2) PDF only    3) Both PNG & PDF\n');
  idx = input('  Select [3]: ');
  if isempty(idx), idx = 3; end

  fmt_map = {'png', 'pdf', 'both'};
  fmt = fmt_map{min(idx, 3)};

  try
    export_plots([], fullfile(ws.results_dir, 'plots'), fmt);
  catch e
    fprintf('  [ERROR] %s\n', e.message);
  end
end


%% ========================================================================
%  FULL AUTOMATED PIPELINE
%  ========================================================================

function ws = menu_full_pipeline(ws)
  fprintf('\n');
  fprintf('  ╔══════════════════════════════════════════════════════╗\n');
  fprintf('  ║          AUTOMATED FULL PIPELINE                    ║\n');
  fprintf('  ╚══════════════════════════════════════════════════════╝\n');
  fprintf('\n');
  fprintf('  This will run the complete pipeline end-to-end:\n');
  fprintf('    1. Generate a test signal (sine + harmonics + noise)\n');
  fprintf('    2. Perform all analysis (time, FFT, frequency, noise)\n');
  fprintf('    3. Design and apply a low-pass Butterworth filter\n');
  fprintf('    4. Evaluate performance (SNR, RMSE, comparison)\n');
  fprintf('    5. Export everything (WAV, CSV, PNG/PDF)\n');
  fprintf('\n');

  confirm = input('  Proceed? (y/n) [y]: ', 's');
  if strcmpi(confirm, 'n')
    fprintf('  Cancelled.\n');
    return;
  end

  fprintf('\n  ── Step 1/5: Generating Test Signal ──\n');
  % Create a composite signal: 200Hz + 800Hz + 2500Hz harmonics
  fs = 44100;
  duration = 2.0;
  t = (0:1/fs:duration-1/fs)';
  clean_sig = sin(2*pi*200*t) + 0.5*sin(2*pi*800*t) + 0.3*sin(2*pi*2500*t);

  % Add white noise at 10 dB SNR
  sig_power = mean(clean_sig.^2);
  target_snr = 10;
  noise_power = sig_power / (10^(target_snr/10));
  noise = sqrt(noise_power) * randn(size(clean_sig));
  noisy_sig = clean_sig + noise;

  ws.signal = noisy_sig;
  ws.clean = clean_sig;
  ws.t = t;
  ws.fs = fs;
  ws.filtered = [];
  ws.signal_name = 'Auto: 200+800+2500Hz + noise (10dB SNR)';
  fprintf('  [OK] Signal generated: 200Hz + 800Hz + 2500Hz with 10dB SNR noise\n');
  fprintf('        %d samples at %d Hz (%.1f seconds)\n', length(ws.signal), ws.fs, duration);

  fprintf('\n  ── Step 2/5: Running All Analysis ──\n');

  fprintf('  [2a] Time domain analysis...\n');
  ws.fig_count = ws.fig_count + 1;
  stats = time_domain_analysis(ws.signal, ws.fs, ws.fig_count);

  fprintf('  [2b] FFT analysis...\n');
  ws.fig_count = ws.fig_count + 1;
  [f, mag, ph] = fft_analysis(ws.signal, ws.fs, ws.fig_count);

  fprintf('  [2c] Frequency analysis...\n');
  ws.fig_count = ws.fig_count + 1;
  freq_info = frequency_analysis(ws.signal, ws.fs, ws.fig_count);

  fprintf('  [2d] Noise analysis...\n');
  ws.fig_count = ws.fig_count + 1;
  noise_info = noise_analysis(ws.signal, ws.fs, ws.fig_count);

  fprintf('\n  ── Step 3/5: Filter Design & Application ──\n');
  % Design a low-pass Butterworth at 1500 Hz to keep 200Hz and 800Hz,
  % attenuate 2500Hz component
  params = struct();
  params.fc = 1500;
  params.order = 6;

  fprintf('  Designing 6th-order Butterworth LPF at 1500 Hz...\n');
  [ws.b, ws.a] = design_filter('lowpass', 'butterworth', ws.fs, params);

  % Show filter response
  ws.fig_count = ws.fig_count + 1;
  filter_response(ws.b, ws.a, ws.fs, ws.fig_count);

  fprintf('  Applying filter (zero-phase filtfilt)...\n');
  ws.filtered = apply_filter(ws.b, ws.a, ws.signal, 'filtfilt');
  fprintf('  [OK] Filter applied.\n');

  fprintf('\n  ── Step 4/5: Performance Evaluation ──\n');
  snr_before = compute_snr(ws.clean, ws.signal);
  snr_after  = compute_snr(ws.clean, ws.filtered);
  [rmse_val, nrmse_val] = compute_rmse(ws.clean, ws.filtered);

  fprintf('\n  ┌─────────── RESULTS ───────────┐\n');
  fprintf('  │ SNR Before  : %8.2f dB     │\n', snr_before);
  fprintf('  │ SNR After   : %8.2f dB     │\n', snr_after);
  fprintf('  │ Improvement : %8.2f dB     │\n', snr_after - snr_before);
  fprintf('  │ RMSE        : %8.6f       │\n', rmse_val);
  fprintf('  │ NRMSE       : %8.6f       │\n', nrmse_val);
  min_len = min(length(ws.clean), length(ws.filtered));
  r = corr(ws.clean(1:min_len), ws.filtered(1:min_len));
  fprintf('  │ Correlation : %8.6f       │\n', r);
  fprintf('  └────────────────────────────────┘\n');

  % Comparison plots
  ws.fig_count = ws.fig_count + 1;
  metrics = compare_signals(ws.signal, ws.filtered, ws.clean, ws.fs, ws.fig_count);

  fprintf('\n  ── Step 5/5: Exporting Results ──\n');

  % Export WAV
  export_wav(ws.signal, ws.fs, fullfile(ws.results_dir, 'filtered', 'original_signal.wav'));
  export_wav(ws.filtered, ws.fs, fullfile(ws.results_dir, 'filtered', 'filtered_signal.wav'));

  % Export CSV
  min_len = min([length(ws.t), length(ws.signal), length(ws.filtered), length(ws.clean)]);
  data = [ws.signal(1:min_len), ws.filtered(1:min_len), ws.clean(1:min_len)];
  headers = {'Time_s', 'Original_Noisy', 'Filtered', 'Clean_Reference'};
  export_csv(ws.t(1:min_len), data, headers, ...
             fullfile(ws.results_dir, 'data', 'pipeline_data.csv'));

  % Export Plots
  export_plots([], fullfile(ws.results_dir, 'plots'), 'both');

  fprintf('\n  ╔══════════════════════════════════════════════════════╗\n');
  fprintf('  ║  FULL PIPELINE COMPLETE!                            ║\n');
  fprintf('  ║                                                      ║\n');
  fprintf('  ║  Results saved to: results/                          ║\n');
  fprintf('  ║    ├── filtered/  (WAV files)                        ║\n');
  fprintf('  ║    ├── plots/     (PNG & PDF figures)                ║\n');
  fprintf('  ║    └── data/      (CSV data)                         ║\n');
  fprintf('  ╚══════════════════════════════════════════════════════╝\n');
end
