# Detailed Theory: Audio Signal Analyzer & Noise Removal System

This document provides the complete mathematical and theoretical foundation for the Digital Signal Processing (DSP) laboratory project. This is perfect for answering conceptual questions during a viva.

## 1. The Nyquist-Shannon Sampling Theorem
The foundation of digital signal processing is sampling. Continuous-time analog signals must be sampled at discrete time intervals.
The Nyquist Theorem states that to perfectly reconstruct a signal, the sampling frequency ($F_s$) must be strictly greater than twice the highest frequency component ($F_{max}$) present in the signal:
**$F_s > 2 \cdot F_{max}$**

In our project, we use $F_s = 8000$ Hz. This means the absolute maximum frequency we can accurately represent (the Nyquist limit) is $4000$ Hz. If we try to generate or filter frequencies above 4000 Hz, **Aliasing** will occur, where high frequencies "fold back" and disguise themselves as lower frequencies.

## 2. Signal Synthesis and Noise
The project constructs a synthetic signal to test the filter.
*   **Desired Signal:** Created by summing two pure sinusoidal waves:
    $x(t) = \sin(2\pi \cdot f_1 \cdot t) + 0.6\sin(2\pi \cdot f_2 \cdot t)$
*   **Interference Tone:** A high-frequency sinusoidal artifact:
    $i(t) = 0.3\sin(2\pi \cdot f_3 \cdot t)$
*   **Additive White Gaussian Noise (AWGN):** Background static modeled as a random Gaussian variable with a mean of 0 and a variance $\sigma^2$. White noise contains equal power across all frequencies.

The final observed signal is:
$y(t) = x(t) + i(t) + \text{AWGN}$

## 3. Infinite Impulse Response (IIR) Butterworth Filters
To remove the interference and AWGN, we design an IIR digital filter. The **Butterworth filter** was chosen because it is designed to have a frequency response that is as flat as possible in the passband (it has no "ripples", which means it does not distort the amplitude of the desired frequencies).

The magnitude response of an N-th order Butterworth low-pass filter is:
$|H(j\omega)| = \frac{1}{\sqrt{1 + (\frac{\omega}{\omega_c})^{2N}}}$
Where $\omega_c$ is the cutoff frequency (-3dB point) and $N$ is the filter order. A higher order $N$ results in a steeper roll-off (a sharper transition between the passband and stopband).

**Zero-Phase Filtering (`filtfilt`)**
Standard IIR filters introduce *phase distortion* (they delay different frequencies by different amounts of time, shifting the wave left/right). To solve this, we use zero-phase filtering. The signal is passed through the filter forward, reversed in time, and passed through the filter again. This perfectly cancels out all phase shifts, allowing the filtered signal to exactly align with the original signal in the time domain.

## 4. The Fast Fourier Transform (FFT)
To analyze the signal in the frequency domain, we compute the Discrete Fourier Transform (DFT) using the highly optimized FFT algorithm.
The FFT converts our time-domain array into an array of complex numbers representing frequency bins.
$X(k) = \sum_{n=0}^{N-1} x(n) e^{-j2\pi kn/N}$

**Single-Sided Magnitude Scaling**
Raw FFT output is mathematical and two-sided (mirroring negative frequencies). To get real physical magnitude (in dB):
1.  Take the absolute value: `abs(fft())`
2.  Divide by $N$ (number of samples) to normalize the amplitude.
3.  Discard the second half of the array (the negative frequencies).
4.  Multiply the remaining values (except DC and Nyquist) by **2** to conserve the energy lost from discarding the negative half.
5.  Convert to Decibels: $20 \log_{10}(X)$

## 5. Performance Metrics
To prove the filter worked mathematically, we evaluate the system power before and after processing.

**Signal-to-Noise Ratio (SNR)**
Measures the ratio of desired signal power to noise power, expressed in decibels (dB).
$\text{Power} = \frac{1}{N}\sum (signal)^2$
$SNR_{dB} = 10 \log_{10} \left( \frac{\text{Power}_{clean}}{\text{Power}_{noise}} \right)$
An increase in SNR (e.g., from +10dB to +20dB) proves that noise was successfully eliminated.

**Root Mean Square Error (RMSE)**
Measures the average distance between the filtered signal and the theoretically perfect clean signal.
$RMSE = \sqrt{ \frac{1}{N} \sum (\text{filtered} - \text{clean})^2 }$
A lower RMSE (closer to 0) indicates a highly successful recovery of the desired signal.
