import numpy as np
import matplotlib.pyplot as plt
from scipy import signal
from scipy.io import wavfile
import os
import csv

def main():
    print("========== STARTING DSP PIPELINE (Python Equivalent) ==========\n")
    
    print("Choose Input Signal Source:")
    print("  1. Generate Synthetic Multi-tone Signal (Default)")
    print("  2. Load Audio File (.wav)")
    choice = input("Choice [1 or 2, default: 1]: ").strip()
    
    if choice == '2':
        filepath = input("Enter path to .wav file: ").strip()
        if not os.path.exists(filepath):
            print(f"Error: File '{filepath}' not found.")
            return
            
        fs, raw_signal = wavfile.read(filepath)
        
        # Normalize to -1 to 1 float if it's integer
        if raw_signal.dtype == np.int16:
            raw_signal = raw_signal.astype(np.float32) / 32768.0
        elif raw_signal.dtype == np.int32:
            raw_signal = raw_signal.astype(np.float32) / 2147483648.0
            
        # Convert stereo to mono if needed
        if len(raw_signal.shape) > 1 and raw_signal.shape[1] > 1:
            raw_signal = np.mean(raw_signal, axis=1)
            
        clean_signal = raw_signal
        N = len(clean_signal)
        duration = N / fs
        t = np.arange(0, duration, 1/fs)
        # Handle rounding errors in arange vs N
        if len(t) > N: t = t[:N]
        elif len(t) < N: t = np.pad(t, (0, N - len(t)), 'edge')
        
        print(f"Loaded audio file: {filepath} ({duration:.2f} seconds, Fs={fs} Hz)")
        
        target_snr_dB = 10
        sig_power = np.mean(clean_signal**2)
        noise_power = sig_power / (10**(target_snr_dB / 10))
        np.random.seed(42)
        noise = np.sqrt(noise_power) * np.random.randn(N)
        noisy_signal = clean_signal + noise
        
    else:
        # --- Step 1: Generate Input Signal & Noise ---
        fs = 8000
        duration = 1.0
        t = np.arange(0, duration, 1/fs)
        N = len(t)
        
        use_custom = input("Do you want to enter custom frequencies? (y/n) [default: n]: ").strip().lower()
        if use_custom == 'y':
            f1 = float(input("Enter first frequency (Hz)  [e.g., 200] : ") or 200)
            f2 = float(input("Enter second frequency (Hz) [e.g., 600] : ") or 600)
            f3 = float(input("Enter noise frequency (Hz)  [e.g., 2500]: ") or 2500)
        else:
            f1, f2, f3 = 200, 600, 2500
        
        clean_signal = (np.sin(2 * np.pi * f1 * t) + 
                        0.6 * np.sin(2 * np.pi * f2 * t) + 
                        0.3 * np.sin(2 * np.pi * f3 * t))
                        
        target_snr_dB = 10
        sig_power = np.mean(clean_signal**2)
        noise_power = sig_power / (10**(target_snr_dB / 10))
        np.random.seed(42) # For reproducibility
        noise = np.sqrt(noise_power) * np.random.randn(N)
        noisy_signal = clean_signal + noise
        
    print(f"\n[OK] Step 1: Signal Ready ({target_snr_dB} dB SNR)")
    
    # --- Step 2: Time Domain Analysis ---
    rms_val = np.sqrt(np.mean(noisy_signal**2))
    peak_val = np.max(np.abs(noisy_signal))
    crest_factor = peak_val / rms_val
    print(f"[OK] Step 2: Time Domain Stats -> RMS: {rms_val:.3f}, Peak: {peak_val:.3f}, Crest: {crest_factor:.3f}")
    
    # --- Step 3: FFT Analysis ---
    NFFT = 2**int(np.ceil(np.log2(N)))
    X = np.fft.fft(noisy_signal, NFFT)
    X_mag = np.abs(X[:NFFT//2 + 1]) / N
    X_mag[1:-1] = 2 * X_mag[1:-1]
    
    eps = np.finfo(float).eps
    X_dB = 20 * np.log10(X_mag + eps)
    f_axis = np.linspace(0, fs/2, NFFT//2 + 1)
    
    print(f"[OK] Step 3: FFT Computed ({NFFT} points)")
    
    # --- Step 4: Filter Design & Application ---
    filter_order = 6
    fc = 1000
    if fc >= fs/2:
        fc = (fs/2) * 0.9 # Prevent cutoff > nyquist
    Wn = fc / (fs / 2)
    
    b, a = signal.butter(filter_order, Wn, btype='low')
    filtered_signal = signal.filtfilt(b, a, noisy_signal)
    
    w_response, H = signal.freqz(b, a, worN=1024, fs=fs)
    
    print(f"[OK] Step 4: {filter_order}th-Order LPF Designed (fc={fc} Hz) and Applied")
    
    # --- Step 5: Evaluation (SNR & RMSE) ---
    noise_before = noisy_signal - clean_signal
    snr_before = 10 * np.log10(np.mean(clean_signal**2) / np.mean(noise_before**2))
    
    noise_after = filtered_signal - clean_signal
    snr_after = 10 * np.log10(np.mean(clean_signal**2) / np.mean(noise_after**2))
    
    rmse_val = np.sqrt(np.mean(noise_after**2))
    
    print("[OK] Step 5: Evaluation Complete")
    print(f"     -> SNR Before : {snr_before:5.2f} dB")
    print(f"     -> SNR After  : {snr_after:5.2f} dB (Improvement: {snr_after-snr_before:.2f} dB)")
    print(f"     -> RMSE After : {rmse_val:5.4f}")
    
    # --- Step 6: Visualization ---
    plt.figure(figsize=(12, 10))
    
    # Panel 1: Time Domain (Noisy vs Filtered)
    plt.subplot(2, 1, 1)
    plot_points = min(N, int(0.04 * fs))
    if plot_points == 0: plot_points = N
    plt.plot(t[:plot_points], noisy_signal[:plot_points], 'r', linewidth=1, label='Original Noisy Signal')
    plt.plot(t[:plot_points], filtered_signal[:plot_points], 'b', linewidth=1, label='Filtered Output Signal')
    plt.grid(True)
    plt.title('Time Domain: Original Noisy Signal vs Filtered Output (First 40ms)')
    plt.xlabel('Time (seconds)')
    plt.ylabel('Amplitude')
    plt.legend(loc='upper right')
    
    # Panel 2: Frequency Spectrum
    plt.subplot(2, 1, 2)
    Xf = np.fft.fft(filtered_signal, NFFT)
    Xf_mag = np.abs(Xf[:NFFT//2 + 1]) / N
    Xf_mag[1:-1] = 2 * Xf_mag[1:-1]
    Xf_dB = 20 * np.log10(Xf_mag + eps)
    
    plt.plot(f_axis, X_dB, 'r', linewidth=1, label='Original Noisy Spectrum')
    plt.plot(f_axis, Xf_dB, 'b', linewidth=1, label='Filtered Spectrum')
    plt.xlim(0, fs/2)
    plt.grid(True)
    plt.title('Frequency Spectra: Highlighting Noise Removal')
    plt.xlabel('Frequency (Hz)')
    plt.ylabel('Magnitude (dB)')
    plt.legend(loc='upper right')
    
    plt.tight_layout()
    print("[OK] Step 6: Visualizations Generated")
    
    # --- Step 7: Export Data & Audio ---
    out_dir = 'dsp_pipeline'
    if not os.path.exists(out_dir):
        os.makedirs(out_dir)
        
    wav_file = os.path.join(out_dir, 'filtered_audio.wav')
    max_val = np.max(np.abs(filtered_signal))
    if max_val > 0:
        normalized_audio = np.int16(filtered_signal / max_val * 32767)
    else:
        normalized_audio = np.int16(filtered_signal)
    wavfile.write(wav_file, fs, normalized_audio)
    
    png_file = os.path.join(out_dir, 'dsp_summary_plot.png')
    plt.savefig(png_file, dpi=300)
    
    # Truncate CSV write if it's a massive audio file to prevent 10GB CSVs
    max_csv_rows = min(N, 10000) 
    csv_file = os.path.join(out_dir, 'signal_data.csv')
    with open(csv_file, 'w', newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['Time_s', 'Clean', 'Noisy', 'Filtered', 'Error'])
        for i in range(max_csv_rows):
            writer.writerow([t[i], clean_signal[i], noisy_signal[i], filtered_signal[i], clean_signal[i]-filtered_signal[i]])
            
    print(f"[OK] Step 7: Exported Audio ({wav_file}), Plot ({png_file}), CSV ({csv_file})")
    if N > max_csv_rows:
        print(f"       Note: CSV truncated to first {max_csv_rows} rows due to file size limits.")
    print("\n========== PIPELINE COMPLETE ==========\n")

if __name__ == "__main__":
    main()
