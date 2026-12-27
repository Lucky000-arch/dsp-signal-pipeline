# Code Explanation: Line-by-Line Breakdown

This document provides a detailed, line-by-line explanation of the entire `main.m` 134-line dashboard script. It is designed to help a slow learner fully understand the mechanics of the code before their viva presentation.

---

### Setup and UI Construction

```matlab
function main()
```
Starts the entire program. Everything is inside this main function so variables don't leak into the global workspace.

```matlab
    try pkg load signal; catch, end 
```
Attempts to load the `signal` package, which Octave requires to run filtering functions like `butter` and `filtfilt`. The `try/catch` ensures it won't crash if the package is already loaded.

```matlab
    d = struct('fs', 8000, 't', [], 'clean', [], 'noisy', [], 'filt', [], 'N', 0);
```
Creates a central "Data Structure" named `d`. This is like a single folder that holds all our critical variables (sampling rate, time vector, and the audio arrays). 

```matlab
    p_bg = [0.95 0.97 0.99]; 
```
Defines a light-blue RGB color array that will be used as the background color for our panels.

```matlab
    f1 = figure('Position', [50, 50, 950, 620], 'Name', 'DSP Analyzer - Control Center', 'Color', 'w');
```
Creates the first pop-up window (Figure 1). Sets its pixel dimensions (950x620) and makes the background white (`'w'`).

```matlab
    p_in = uipanel('Title', '1. Input Parameters', 'Parent', f1, 'Units', 'pixels', 'Position', [10 340 320 270], ...);
```
Draws the first grey UI Panel box on the left side of `f1` to hold our input text boxes.

*(The following dozen lines use `uicontrol` to draw the labels, text boxes, and dropdown menus. For brevity, they all follow this exact format:)*
```matlab
    uicontrol(p_in, 'Style', 'text', 'Position', [...], 'String', 'Fs (Hz):'); 
    e_fs = uicontrol(p_in, 'Style', 'edit', 'Position', [...], 'String', '8000');
```
*   `Style`, `'text'`: Just plain text on the screen.
*   `Style`, `'edit'`: A white box the user can type into. We save this box into a variable (like `e_fs`) so we can read what the user typed later on.

```matlab
    uicontrol(p_in, 'Position', [10 55 140 45], 'String', 'Generate Synth', 'Callback', @cb_gen);
```
Creates the "Generate Synth" button. The crucial part is `'Callback', @cb_gen`. This tells the computer: *"When the user clicks this button, instantly run the function named `cb_gen`."*

```matlab
    uicontrol(p_in, 'Position', [10 10 90 35], 'String', '▶ Original', 'Callback', @(~,~)play_audio(d.clean, d.fs));
```
Creates an Audio Playback button. Instead of pointing to a named function, it runs a tiny anonymous function `@(~,~)` that immediately passes the clean audio array into our custom `play_audio` function.

```matlab
    t_sum = uicontrol(p_sum, 'Style', 'text', 'String', 'Awaiting Generation...', 'HorizontalAlignment', 'left', 'FontName', 'Courier');
```
Creates the massive Analysis Summary text box. We use `Courier` font so that all the letters and numbers line up perfectly in a monospaced grid (like a terminal).

```matlab
    ax_t = axes('Parent', f1, 'Position', [0.4 0.1 0.56 0.35]); 
```
Creates the empty Graphing Axis (`ax_t`) in Figure 1 where we will eventually plot the Time Domain signals.

---

### Logic and Validation

```matlab
    function valid = validate_inputs()
```
This helper function runs before we do any math to make sure the user didn't type anything illegal (like negative frequencies).

```matlab
        Fs = str2double(get(e_fs, 'String')); 
        fc = str2num(get(e_fc, 'String'));
```
Uses `get` to grab the text from the UI boxes, and `str2double` / `str2num` to convert that text into actual math numbers.

```matlab
        if any(fc>=Fs/2), errordlg('Cutoff must be valid and < Nyquist.'); return; end
```
The Nyquist Theorem check! If the user's cutoff frequency is greater than half the sampling rate, it pops up an Error Dialog (`errordlg`) and stops the program.

---

### Signal Generation & Callbacks

```matlab
    function cb_gen(~,~)
```
The callback function that runs when "Generate Synth" is clicked.

```matlab
        d.fs = str2double(get(e_fs, 'String')); f1 = str2double(get(e_f1, 'String')); ...
        d.t = (0:1/d.fs:1)'; d.N = length(d.t); 
```
Reads the frequencies, then generates `d.t` (the Time Vector). It creates an array starting at 0, stepping by `1/fs`, up to 1 second. `d.N` counts how many samples were created (usually 8000).

```matlab
        d.clean = sin(2*pi*f1*d.t) + 0.6*sin(2*pi*f2*d.t); 
```
The formula for our desired signal: two sine waves (at frequencies `f1` and `f2`) added together.

```matlab
        d.noisy = d.clean + 0.3*sin(2*pi*f3*d.t) + randn(d.N,1)*sqrt(mean(d.clean.^2)/10);
```
Generates the noisy signal. It takes the clean signal, adds the high-pitch interference sine wave (`f3`), and adds White Gaussian Noise using `randn`. The `sqrt` math just scales the static so the SNR starts at exactly 10dB.

---

### The Filtering Engine

```matlab
    function cb_filter(~,~)
```
The callback function that runs when "Apply Filter" is clicked.

```matlab
        Wn = fc/(d.fs/2); idx = get(p_type, 'Value');
```
Converts the Cutoff frequency into a normalized frequency (`Wn` between 0 and 1) required by Octave. It then checks which item was selected in the Filter Type dropdown list (`idx`).

```matlab
        if idx==1, [b,a]=butter(ord,Wn,'low'); elseif idx==2, [b,a]=butter(ord,Wn,'high'); ...
```
Based on the dropdown `idx`, it designs the correct Butterworth filter. `butter` returns `b` and `a`, which are the mathematical coefficients of the filter.

```matlab
        d.filt = filtfilt(b, a, d.noisy); 
```
Applies the filter! `filtfilt` pushes the noisy audio through the `b` and `a` coefficients forward and backward to prevent phase delay. The cleaned output is stored in `d.filt`.

```matlab
        p_in = mean((d.noisy-d.clean).^2); p_out = mean((d.filt-d.clean).^2); p_clean = mean(d.clean.^2);
```
Calculates Power. `p_in` is the variance of the original noise. `p_out` is the variance of the remaining noise after filtering.

```matlab
        snr_in = 10*log10(p_clean/p_in); 
        snr_out = 10*log10(p_clean/p_out); 
        rmse = sqrt(p_out); 
        n_red = max(0, 100*(1-p_out/p_in));
```
Standard DSP performance metrics. It converts the power ratios into Decibels (dB) using `10*log10`. It calculates the percentage of noise reduction (`n_red`).

```matlab
        set(t_sum, 'String', sprintf([...], ...));
```
Takes all those calculated metrics and injects them into the giant formatted text block on the UI.

---

### Plotting and Math Visualization

```matlab
    function plot_signals(b, a)
```
This function handles drawing all the graphs on both screens.

```matlab
        plot(ax_t, d.t, d.noisy, 'Color', [1 0.6 0.6]); 
        plot(ax_t, d.t, d.filt, 'Color', [0 0.3 0.8]); 
```
Draws the Time Domain graph. The noisy signal is drawn in light red, and the filtered signal is drawn right on top of it in dark blue.

```matlab
        nfft = 2^nextpow2(d.N); 
        f_ax = d.fs/2 * linspace(0, 1, nfft/2+1);
```
Prepares the X-axis for the frequency spectrum. `nfft` rounds our sample length up to the nearest power of 2 (e.g., 8000 becomes 8192) which makes the FFT algorithm run much faster.

```matlab
        Xn = abs(fft(d.noisy, nfft))/d.N; 
        Xn=Xn(1:nfft/2+1); 
        Xn(2:end-1)=2*Xn(2:end-1); 
        Xn_db = 20*log10(Xn+eps);
```
**The Mathematical Single-Sided FFT:**
1. Runs the `fft` and takes the absolute magnitude. Divides by `N` to scale it.
2. Throws away the second half of the array (the negative frequencies).
3. Multiplies the remaining values by `2` to make up for the energy we just threw away.
4. Converts the final raw numbers into Decibels (`20*log10`).

```matlab
        [hc, ~] = freqz(b, a, [c], d.fs); mag = 20*log10(abs(hc)+eps);
        plot(ax_h, c, mag, 'ro'); text(ax_h, c+50, -10, 'Cutoff'); 
```
To visualize where the Cutoff Frequency sits on the Filter Response curve, we ask `freqz` to calculate the exact mathematical magnitude (`hc`) at the user's specific cutoff frequency (`c`). We then draw a red circle (`ro`) at that exact coordinate!
