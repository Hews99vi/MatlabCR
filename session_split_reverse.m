load feat_out.mat           % X, y
load seg_out.mat            % fs, win, step, overlap, allWindows, allLabels
assert(exist('tables','var')==1 && exist('fileInfo','var')==1);

% rebuild session labels in the same order as segmentation
sessAll = [];
for i = 1:numel(tables)
    N = height(tables{i});
    nWin = max(floor((N - win)/step) + 1, 0);
    sessAll = [sessAll; repmat(fileInfo{i,2}, nWin, 1)]; %#ok<AGROW>
end

% align lengths defensively
n = size(X,1);
m = min(numel(sessAll), n);
sessAll = sessAll(1:m); X = X(1:m,:); y = y(1:m);

isF = (sessAll=='F');  isM = (sessAll=='M');

% M -> F split
Xtr = X(isM,:);  ytr = y(isM);
Xte = X(isF,:);  yte = y(isF);

% scale using train stats
mu = mean(Xtr,1); sg = std(Xtr,[],1); sg(sg==0)=1;
Xtr = (Xtr - mu)./sg;  Xte = (Xte - mu)./sg;

% simple FFNN
net = patternnet([64 32]); net.performFcn='crossentropy'; net.trainFcn='trainscg'; net.divideFcn='dividetrain';
net = train(net, Xtr', full(ind2vec(ytr')));

probs = net(Xte')'; [~, yhat] = max(probs,[],2);
accM2F = mean(yhat==yte);
fprintf('Session M→F accuracy: %.2f%%\n', 100*accM2F);

% per-user metrics
classes = unique(yte); C = numel(classes);
prec = zeros(C,1); rec = zeros(C,1); f1 = zeros(C,1);
cm = confusionmat(yte, yhat);
for i = 1:C
    TP = cm(i,i); FP = sum(cm(:,i))-TP; FN = sum(cm(i,:))-TP;
    prec(i) = TP/max(TP+FP,1);
    rec(i)  = TP/max(TP+FN,1);
    f1(i)   = 2*prec(i)*rec(i)/max(prec(i)+rec(i),eps);
end
T_M2F = table(classes,prec,rec,f1,'VariableNames',{'User','Precision','Recall','F1'});
disp(T_M2F);
writetable(T_M2F,'per_user_metrics_session_M2F.csv');

% ==== AUTO-SAVE (M→F) ====
outDir = fullfile(pwd, 'results'); if ~exist(outDir,'dir'), mkdir(outDir); end
ts = datestr(now,'yyyymmdd_HHMMSS');

% Confusion matrix
fig = figure('Name','Confusion – FFNN (M→F)');
cm = confusionchart(yte, yhat);
cm.Title = sprintf('Confusion Matrix – FFNN (M→F)  Acc=%.2f%%', 100*accM2F);
exportgraphics(fig, fullfile(outDir, ['confusion_ffnn_session_M2F_' ts '.png']), 'Resolution', 200);

% Per-user metrics CSV
writetable(T_M2F, fullfile(outDir, ['per_user_metrics_session_M2F_' ts '.csv']));