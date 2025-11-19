% features.m


load seg_out.mat  % allWindows, allLabels, fs

numW      = numel(allWindows);
feat_time = cell(numW,1);
feat_freq = cell(numW,1);
feat_all  = cell(numW,1);

for k = 1:numW
    W  = allWindows{k};          % [win x 6]
    ax = W(:,1); ay = W(:,2); az = W(:,3);
    gx = W(:,4); gy = W(:,5); gz = W(:,6);
    mag = sqrt(ax.^2 + ay.^2 + az.^2);

    % ---------- TIME-DOMAIN STATS ----------
    f_time = [ ...
        mean(ax) std(ax) ...
        mean(ay) std(ay) ...
        mean(az) std(az) ...
        mean(gx) std(gx) ...
        mean(gy) std(gy) ...
        mean(gz) std(gz) ...
        mean(mag) std(mag) ...
    ];

    % ---------- FREQUENCY-DOMAIN SUMMARY (magnitude) ----------
    N     = numel(mag);
    Y     = abs(fft(mag));
    Y     = Y(1:floor(N/2));
    freqs = (0:numel(Y)-1)*(fs/N);
    [~,I] = max(Y);
    dom   = freqs(I);           % dominant frequency (Hz)
    energy = sum(Y.^2);         % spectral energy

    f_freq = [dom energy];

    % ---------- CORRELATIONS (acc axes) ----------
    corr_feats = [corr(ax,ay) corr(ax,az) corr(ay,az)];

    % ---------- COMBINED FEATURE VECTOR ----------
    f_all = [f_time f_freq corr_feats];

    feat_time{k} = f_time;
    feat_freq{k} = f_freq;
    feat_all{k}  = f_all;
end

X_time      = cell2mat(feat_time);
X_freq      = cell2mat(feat_freq);
X_combined  = cell2mat(feat_all);
y           = allLabels;        % labels (user IDs)

% For backward compatibility with your other scripts (train_eval, sessions)
X = X_combined;

fprintf('Feature matrices: %d windows  |  time=%d feats  freq=%d  combined=%d\n', ...
        size(X_combined,1), size(X_time,2), size(X_freq,2), size(X_combined,2));

save feat_out.mat X X_time X_freq X_combined y
