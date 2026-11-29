% Base MATLAB. Fifteen coherent records and three FIR filter designs.
clear;
N = 1024; rates = [512 1024 2048]; k = (0:N-1)';
W = exp((-2i*pi/N)*(k*k'));             % DFT basis, reused across records
signals = {@(t) sin(2*pi*24*t), @(t) cos(2*pi*56*t), ...
    @(t) sin(2*pi*96*t), @(t) sin(2*pi*320*t), ...
    @(t) sin(2*pi*24*t)+0.4*cos(2*pi*72*t)};
rows = zeros(15,8); row = 0;
for fs = rates
    for signal = 1:numel(signals)
        row = row+1; t = k/fs; x = signals{signal}(t);
        direct = W*x; fast = fft(x); [~,i] = max(abs(fast(1:N/2+1)));
        denseTime = (0:4*N-1)'/(4*fs);
        exact = signals{signal}(denseTime);
        reconstructed = interpft(x,4*N);
        directTime = timeit(@() W*x); fftTime = timeit(@() fft(x));
        rows(row,:) = [signal, fs, fs/N, (i-1)*fs/N, ...
            max(abs(direct-fast))/N, sqrt(mean(abs(reconstructed-exact).^2)), ...
            directTime, fftTime];
    end
end
disp(array2table(rows,'VariableNames',{'Signal','Fs','BinHz','PeakHz', ...
    'DFTError','ReconstructionRMSE','DirectSeconds','FFTSeconds'}))
% Compare zero-phase-aligned outputs for the same 50 Hz + 250 Hz record.
fs = 1000; t = (0:999)'/fs; clean = sin(2*pi*50*t);
x = clean+0.6*sin(2*pi*250*t); valid = 21:980;
n = -20:20; ideal = 0.2*ones(size(n)); j = n~=0;
ideal(j) = sin(0.2*pi*n(j))./(pi*n(j));
windowed = ideal.*(0.54+0.46*cos(pi*n/20));
filters = {ones(1,5)/5, [1 2 1]/4, windowed/sum(windowed)};
names = {'5-point moving average','3-point binomial','41-tap windowed sinc'};
inputPower = mean((x(valid)-clean(valid)).^2);
for i = 1:numel(filters)
    y = conv(x,filters{i},'same');
    errorPower = mean((y(valid)-clean(valid)).^2);
    fprintf('%s: error-power reduction %.2f%%, SNR improvement %.2f dB\n', ...
        names{i},100*(1-errorPower/inputPower),10*log10(inputPower/errorPower));
end
