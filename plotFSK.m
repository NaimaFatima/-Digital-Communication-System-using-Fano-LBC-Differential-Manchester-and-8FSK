function demodSignal = plotFSK(rowData)
    % Define modulation order and frequency separation
    M = 8;
    freqSep = 100;

    % Create FSK modulator and demodulator objects
    fskmod = comm.FSKModulator(M, freqSep);
    fskdemod = comm.FSKDemodulator(M, freqSep);

    % Modulate the binary data
    modSignal = fskmod(rowData');
    
    snr=2;
    r=awgn(modSignal, snr,'measured');

    % Demodulate the modulated signal
    demodSignal = fskdemod(r);

    % Plot the binary data, modulated signal, and demodulated signal
    figure;
    subplot(4, 1, 1);
    stem(rowData, 'linewidth', 2);
    title(['input Bitstream',num2str(rowData),""]);
    xlabel('Bit Index');
    ylabel('Binary Value');
    axis([0 length(rowData)+1 -0.5 1.5]);

    subplot(4, 1, 2);
    plot(real(modSignal),'linewidth', 2,'color', 'red');
    title('8 FSK Modulated Signal');
    xlabel('Time (samples)');
    ylabel('Amplitude');
    
    subplot(4, 1, 3);
    plot(real(r),'linewidth', 2,'color', 'magenta');
    title('Received Signal');
    xlabel('Time (samples)');
    ylabel('Amplitude');

    subplot(4, 1, 4);
    stem(demodSignal,'linewidth', 2,'color', 'green');
    title('Demodulated Signal');
    xlabel('Bit Index');
    ylabel('Binary Value');
    axis([0 length(rowData)+1 -0.5 1.5]);
end



