% features.m
load seg_out.mat  % allWindows, allLabels, fs

numW = numel(allWindows);
featList = cell(numW,1);

for k = 1:numW
    W = allWindows{k};              % [win x 6]
    ax=W(:,1); ay=W(:,2); az=W(:,3); gx=W(:,4); gy=W(:,5); gz=W(:,6);
    mag = sqrt(ax.^2 + ay.^2 + az.^2);

    % --- simple time stats ---
    f = [mean(ax) std(ax) mean(ay) std(ay) mean(az) std(az) ...
         mean(gx) std(gx) mean(gy) std(gy) mean(gz) std(gz) ...
         mean(mag) std(mag)];

    % --- tiny frequency summary on magnitude ---
    N = numel(mag);
    Y = abs(fft(mag));
    Y = Y(1:floor(N/2));
    freqs = (0:numel(Y)-1)*(fs/N);
    [~,I] = max(Y);
    dom = freqs(I);             % dominant freq (Hz)
    energy = sum(Y.^2);         % spectral energy
    f = [f dom energy];

    % --- axis correlations (accelerometer) ---
    f = [f corr(ax,ay) corr(ax,az) corr(ay,az)];

    featList{k} = f;
end

X = cell2mat(featList);         % feature matrix [numW x numFeat]
y = allLabels;                  % labels (user IDs)

fprintf('Feature matrix: %d windows x %d features\n', size(X,1), size(X,2));
save feat_out.mat X y
