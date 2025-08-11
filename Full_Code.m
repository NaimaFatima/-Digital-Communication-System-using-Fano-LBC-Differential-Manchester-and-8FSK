clear 
clc
close all
%% ID NUMBER
%numbers=[0,2,0,1,8,1,6,0,0,1];
numbers=[0,2,0,1,9,1,6,0,6,5];
%numbers=[0,2,0,2,0,1,6,0,1,2];
%numbers=[0,2,0,2,0,1,6,0,2,1];
%numbers = [0,2,0,2,0,1,6,0,4,0];

% Calculate the probability of occurrence for each number
uniqueNumbers = unique(numbers);
occurrences = histcounts(numbers, [uniqueNumbers, max(uniqueNumbers)+1]);
probabilities = occurrences / numel(numbers);

% Display the unique numbers and their respective probabilities of occurrence
result = [uniqueNumbers', probabilities'];
disp(result);
disp(probabilities');
q= probabilities'

%% Fano Encoding 
minq=min(q);
for i=1:1:length(q)
    for j=1:1:length(q)
        if(q(j)==q(i))
            q(j)=q(j)+minq/10000*j;
        end
    end
end

p=flipud(sort(q));
bf=zeros(length(p),1);

length(p);
for i=1:1:length(p)
    i;    
    cond=0;
    count=1;
        p=flipud(sort(q));
        pq=p;
        while(cond==0)
            [res1,res2,size1,size2]=splitf(pq);
            clear find1
            clear find2
            find1=find(res1==p(i));
            find2=find(res2==p(i));
            sf1=size(find1);
            sf2=size(find2);
            if(sf1(1,1)>0)
                if  (count==1)
                    b(i)=2;
                else
                    b(i)=b(i)*10+2;
                end
                if(size1==1)
                    cond=1;
                    bf(i)=b(i);
                else
                    clear pq
                    pq=res1;
                end
            elseif(sf2(1,1)>0)
                if  (count==1)
                    b(i)=1;
                else
                    b(i)=b(i)*10+1;
                end
                
                if(size2==1)
                    cond=1;
                    bf(i)=b(i);
                else
                    clear pq
                    pq=res2;
                end
            end
        count=count+1;    
        end
end
bf

for i=1:1:length(bf)
    if (i==1)
        s=two2o(bf(i));
    else
        s=strcat(s,two2o(bf(i)));
    end
end

s(end)=' '

%% Convert the fano code into digit
% Split the string into numbers
numbers = strsplit(s, '-');

% Convert the numbers to integers
numbers = str2double(numbers);

% Remove hyphens from the string
S = regexprep(s, '-', '');

% Print the results
disp(numbers);
disp(S);
%%
% Convert numbers to strings
strMatrix = arrayfun(@num2str, numbers, 'UniformOutput', false);

% Find the maximum length of strings in each column
max_length_in_each_column = max(cellfun(@length, strMatrix))
%Convert the double array in bits of messages
doubleArray= numbers;


% Format each element to have three digits
if max_length_in_each_column==3
formattedArray = arrayfun(@(x) sprintf('%03d', x), doubleArray, 'UniformOutput', false);
elseif max_length_in_each_column==4
formattedArray = arrayfun(@(x) sprintf('%04d', x), doubleArray, 'UniformOutput', false);
 end

% Convert the result to a cell array
formattedArray = cell2mat(formattedArray);

% Display the result
disp('Original Double Array:');
disp(doubleArray);

% Get the size (number of rows and columns) of the array
[rowCount, colCount] = size(doubleArray)

disp('Formatted Double Array:');
disp(formattedArray);

reshaped_matrix = reshape(formattedArray,max_length_in_each_column,colCount).'


% Convert the characters to numbers
numeric_matrix = double(reshaped_matrix) - 48;

% Reshape the matrix into the desired format
message = reshape(numeric_matrix.',max_length_in_each_column,colCount).'

%%
%LBC(3,6)
%Encoding
if max_length_in_each_column==3
k=3
n=6;
p=[1 1 0;
  0 1 1;
  1 0 1];
elseif max_length_in_each_column==4
k=4
n=7;
p=[1 0 1;
  0 0 1;
  1 1 0;
  0 1 0];
end

G=[eye(k) p]
C=mod(message*G,2)

%%
%Differential Manchester
[y, figures] = generateManchesterFigures(C);
%%
%Modulation and Demodulation
%8 FSK 
demod = zeros(size(C));

for i = 1:size(C, 1)
    demod(i, :) = plotFSK(C(i, :));
end

disp('Original C:');
disp(C);
disp('Demodulated Data:');
disp(demod);

%%
%Receiver 
% Decoding for LBC(6,3)
R = demod;
H = [p.' eye(n - k)];
H_tras = H.';

E = eye(n);

% Syndrome table
s_matrix = E * H_tras;

S = mod(R * H_tras, 2);

[q, idx] = ismember(S, s_matrix, 'rows');

if idx == 0
    disp('No error detected.');
    decodedMessage = R(:, 1:k);
else
    C_real = bitxor(R, E(:, idx).');
    decodedMessage = C_real(:, 1:k);
end

disp('Decoded Message:');
disp(decodedMessage);

%% Fano Decoding
if message==decodedMessage
    disp("The decoded message is: ")
    disp(numbers)
else
    disp("The message is corrupted Resend")
end