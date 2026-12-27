# The Ultimate Guide to Understanding `main.m`

If you are a beginner or a "slow learner" when it comes to coding, don't worry! This document will break down exactly how the `main.m` file works in simple, plain English. 

You don't need to memorize every single line for your presentation, but understanding the **concepts** will help you answer any questions your professor might ask.

---

## Part 1: Setting up the App
```octave
function main()
    try pkg load signal; catch, end 
```
* **What it does:** The entire code is wrapped inside a master function called `main()`. The second line tries to load the `signal` package, which Octave needs to do DSP (like building filters).

```octave
    d = struct('fs', 8000, 't', [], 'clean', [], 'noisy', [], 'filt', [], 'N', 0);
```
* **What it does:** This creates a "data structure" (like a digital filing cabinet) named `d`. Instead of having dozens of loose variables floating around, we store our sampling rate (`fs`), our time vector (`t`), and our audio signals (`clean`, `noisy`, `filt`) neatly inside `d`.

```octave
    f1 = figure('Position', [50, 50, 950, 620], ...
```
* **What it does:** This opens the actual popup window (Figure 1) on your screen. The `Position` numbers tell the computer exactly where to put it on your monitor and how wide/tall to make it.

---

## Part 2: Building the User Interface (UI)
```octave
    p_in = uipanel('Title', '1. Input Parameters', ...
```
* **What it does:** This draws a grey rectangular box (a panel) with a title. It groups our buttons together visually.

```octave
    e_fs = uicontrol(p_in, 'Style', 'edit', 'String', '8000');
```
* **What it does:** `uicontrol` means "User Interface Control". By setting the Style to `'edit'`, we create a white text box where you can type numbers. We name it `e_fs` so we can read whatever you typed into it later.

```octave
    uicontrol(p_in, 'Position', [...], 'String', 'Generate Synth', 'Callback', @cb_gen);
```
* **What it does:** This creates a clickable Button! The most important part here is `'Callback', @cb_gen`. This tells the computer: *"When the user clicks this button, go run the block of code named `cb_gen`"*.

---

## Part 3: Generating the Audio Signal
When you click the "Generate" button, it runs this code:
```octave
    function cb_gen(~,~)
        d.fs = str2double(get(e_fs, 'String'));
```
* **What it does:** It looks at the text box named `e_fs`, gets the text you typed (e.g., "8000"), and converts it from a string of text into an actual math number (`str2double`). 

```octave
        d.t = (0:1/d.fs:1)'; 
```
* **What it does:** This builds the "Time Vector". It creates a list of time steps from 0 seconds to 1 second. If your sample rate is 8000, it creates 8000 tiny steps. 

```octave
        d.clean = sin(2*pi*f1*d.t) + 0.6*sin(2*pi*f2*d.t); 
        noise_tone = 0.3*sin(2*pi*f3*d.t); 
```
* **What it does:** This is the core DSP math! It generates perfect Sine waves using the frequencies `f1` and `f2` and adds them together to make our "Clean/Desired" signal. Then, it makes a high-pitched noise whistle using frequency `f3`.

```octave
        awgn = randn(d.N,1); 
        d.noisy = d.clean + noise_tone + awgn;
```
* **What it does:** `randn` creates random numbers, which sounds like TV static (White Noise). Finally, it adds the clean signal + the whistle noise + the static together to create your final `noisy` signal!

---

## Part 4: The Digital Filter (The Core Project)
When you click "Apply Filter", it runs this code:
```octave
    function cb_filter(~,~)
        fc = str2num(get(e_fc, 'String'));
        Wn = fc / (d.fs/2);
```
* **What it does:** It reads the Cutoff Frequency you typed in. Then, it calculates `Wn`. Filters in Octave require a "normalized" frequency between 0 and 1. So, we divide your cutoff frequency by the Nyquist limit (`fs/2`).

```octave
        [b, a] = butter(ord, Wn, 'low');
```
* **What it does:** This is the magic line. It asks Octave to design a Butterworth filter using your cutoff frequency. It returns two arrays of numbers, `b` and `a`. These numbers are the literal mathematical coefficients that define how the filter shapes sound.

```octave
        d.filt = filtfilt(b, a, d.noisy); 
```
* **What it does:** This applies the filter (`b`, `a`) to your noisy audio. We use `filtfilt` instead of `filter` because `filtfilt` runs the audio forward and then backward through the math. This prevents the audio from being delayed or "shifted" in time (this is called Zero-Phase filtering).

---

## Part 5: Drawing the Frequency Spectrum (FFT)
To show the Professor what frequencies exist in the sound, we use FFT (Fast Fourier Transform).
```octave
        Xn = abs(fft(d.noisy, nfft)) / d.N;
```
* **What it does:** `fft()` is the math algorithm that converts a Time signal (squiggly lines) into a Frequency spectrum (spikes). We take the absolute value (`abs`) because FFT produces complex imaginary numbers, and we just want the real magnitude.

```octave
        Xn = Xn(1:nfft/2+1);
        Xn(2:end-1) = 2 * Xn(2:end-1);
```
* **What it does:** The FFT naturally produces a mirrored graph (it shows negative frequencies). We don't need negative frequencies, so we chop the graph in half (taking only the first half). Because we threw away half the energy, we have to multiply the remaining half by `2` to keep the math perfectly accurate!

```octave
        Xn_db = 20*log10(Xn + eps);
        plot(ax_f1, f_ax, Xn_db);
```
* **What it does:** We convert the raw numbers into Decibels (dB) using logarithms, because human ears hear in logarithmic scales. Finally, `plot()` draws the graph on your screen!
