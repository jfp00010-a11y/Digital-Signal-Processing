% Recover a 50 Hz sine wave from a record with 250 Hz interference.
clear; close all;
fs = 1000; N = 1000; t = (0:N-1)/fs;
clean = sin(2*pi*50*t);
measured = clean + 0.6*sin(2*pi*250*t);
% Design a symmetric 41-tap windowed-sinc low-pass FIR.
M = 20; n = -M:M; cutoff = 100/fs;
h = zeros(size(n)); h(n==0) = 2*cutoff;
j = n~=0; h(j) = sin(2*pi*cutoff*n(j))./(pi*n(j));
h = h .* (0.54+0.46*cos(pi*n/M)); h = h/sum(h);
filtered = conv(measured,h);
aligned = filtered(M+(1:N));
valid = M+1:N-M;
snr_db = @(x) 10*log10(sum(clean(valid).^2)/sum((x(valid)-clean(valid)).^2));
fprintf('Input SNR %.2f dB; output SNR %.2f dB\n',snr_db(measured),snr_db(aligned));
% Model one period of the steady-state output for a coherent DFT.
steady = real(ifft(fft(measured).*fft(h,N)));
f = (0:N/2)*fs/N;
for signal = [measured; steady].'
    a = abs(fft(signal))/N; a = a(1:N/2+1); a(2:end-1) = 2*a(2:end-1);
    plot(f,20*log10(max(a,1e-8))); hold on
end
grid on; ylim([-100 5]); xlim([0 fs/2]); legend('Input','Filtered')
xlabel('Frequency (Hz)'); ylabel('Amplitude (dB re 1)'); title('One-sided amplitude spectrum');
