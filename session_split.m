load feat_out.mat            % gives X, y
load seg_out.mat             % gives allWindows, allLabels, fs, win, step, overlap

% Safety: ensure we have tables + fileInfo from earlier steps
assert(exist('tables','var')==1 && exist('fileInfo','var')==1, ...
    'Run loaddata, loadcsvs, preprocessing first (to have tables & fileInfo).');

% Rebuild session labels per window in the SAME order as segmentation.m
sessAll = [];
for i = 1:numel(tables)
    N = height(tables{i});
    if N < win
        nWin = 0;
    else
        nWin = floor((N - win) / step) + 1;
    end
    sessAll = [sessAll; repmat(fileInfo{i,2}, nWin, 1)]; %#ok<AGROW> % 'F' or 'M'
end

% Align lengths (just in case rounding differs by 1 at the end)
n = size(X,1);
if numel(sessAll) ~= n
    warning('session_split:LengthMismatch', ...
        'sessAll (%d) != size(X,1) (%d). Truncating to min length.', numel(sessAll), n);
    m = min(numel(sessAll), n);
    sessAll = sessAll(1:m);
    X = X(1:m,:); y = y(1:m);
end

% Build masks
isF = (sessAll=='F');
isM = (sessAll=='M');

% Train on F, test on M   (swap to do M->F)
Xtr = X(isF,:);  ytr = y(isF);
Xte = X(isM,:);  yte = y(isM);

% Scale by train stats
mu = mean(Xtr,1); sg = std(Xtr,[],1); sg(sg==0)=1;
Xtr = (Xtr - mu)./sg;  Xte = (Xte - mu)./sg;

% (Optional) feature selection
try
    idx = fscmrmr(Xtr,ytr);
    keep = idx(1:round(0.6*numel(idx)));
    Xtr2 = Xtr(:,keep); Xte2 = Xte(:,keep);
catch
    Xtr2 = Xtr; Xte2 = Xte;
end

% FFNN
net = patternnet([64 32]);
net.performFcn='crossentropy'; net.trainFcn='trainscg'; net.divideFcn='dividetrain';
net = train(net, Xtr2', full(ind2vec(ytr')));

probs = net(Xte2')'; [~, yhat] = max(probs,[],2);
accF2M = mean(yhat==yte);
fprintf('Session F→M accuracy: %.2f%%\n', 100*accF2M);

% Per-user precision/recall/F1
classes = unique(yte); C = numel(classes);
prec = zeros(C,1); rec = zeros(C,1); f1 = zeros(C,1);
cm = confusionmat(yte, yhat);
for i = 1:C
    TP = cm(i,i); FP = sum(cm(:,i))-TP; FN = sum(cm(i,:))-TP;
    prec(i) = TP / max(TP+FP,1);
    rec(i)  = TP / max(TP+FN,1);
    f1(i)   = 2*prec(i)*rec(i)/max(prec(i)+rec(i),eps);
end
Tmetrics = table(classes,prec,rec,f1, 'VariableNames',{'User','Precision','Recall','F1'});
disp(Tmetrics);
writetable(Tmetrics,'per_user_metrics_session_F2M.csv');

% ==== AUTO-SAVE (F→M) ====
outDir = fullfile(pwd, 'results'); if ~exist(outDir,'dir'), mkdir(outDir); end
ts = datestr(now,'yyyymmdd_HHMMSS');

% Confusion matrix
fig = figure('Name','Confusion – FFNN (F→M)');
cm = confusionchart(yte, yhat);
cm.Title = sprintf('Confusion Matrix – FFNN (F→M)  Acc=%.2f%%', 100*accF2M);
exportgraphics(fig, fullfile(outDir, ['confusion_ffnn_session_F2M_' ts '.png']), 'Resolution', 200);

% Per-user metrics CSV
writetable(Tmetrics, fullfile(outDir, ['per_user_metrics_session_F2M_' ts '.csv']));