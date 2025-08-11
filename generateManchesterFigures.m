function [y, figures] = generateManchesterFigures(C)
    % C: Input matrix
    % y: Output signal
    % figures: Figure handles
    % Get the number of rows and columns in the matrix
    
    [numRows, numCols] = size(C);

    % Initialize figures array
    figures = gobjects(numRows, 1);

    % Initialize y
    y = cell(numRows, 1);

    % Loop through each row
    for p = 1:numRows
        % Extract the i-th row
        b = C(p, :);

        n = length(b);
        N = 0:n-1;
        % bit-mapping
        m = [];

        ref = 0;

        if b(1) == 0
            m(1) = -5;
            ref = 1;
        else
            m(1) = 5;
            ref = 0;
        end

        for i = 2:n
            if b(i) == 1 && ref == 1
                m(i) = 5;
                ref = 0;
            elseif b(i) == 1 && ref == 0
                m(i) = -5;
                ref = 1;
            elseif b(i) == 0 && ref == 1
                m(i) = -5;
                ref = 1;
            elseif b(i) == 0 && ref == 0
                m(i) = 5;
                ref = 0;
            end
        end
        m;

        % pulse shaping
        t = 0:0.01:n;
        i = 1;
        mid = 0.5;
        min = 0;

        for j = 1:length(t)
            if t(j) >= min && t(j) <= mid
                y{p}(j) = m(i);
            elseif t(j) > mid && t(j) <= i
                if m(i) == 5
                    y{p}(j) = m(i) - 10;
                else
                    y{p}(j) = m(i) + 10;
                end
            else
                y{p}(j) = y{p}(j - 1);
                i = i + 1;
                min = min + 1;
                mid = mid + 1;
            end
        end

        % plotting
        figures(p) = figure;
        subplot(211)
        stairs(N, b, 'linewidth', 2)
        axis([0 (n-1) -2 2])
        title(['input Bitstream',num2str(b),""])
        xlabel('time')
        ylabel('Amplitude')
        grid on

        subplot(212)
        plot(t, y{p},'linewidth', 2,'color', 'green')
        axis([0 (n-1) -10 10])
        hold on
        plot(N, zeros(1, n), 'linewidth', 3)
        title('Differential Manchester')
        xlabel('time')
        ylabel('Amplitude')
        grid on
    end
end
