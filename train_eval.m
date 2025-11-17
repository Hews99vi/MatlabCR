% train_eval.m
load feat_out.mat  % X, y

% 80/20 split
cv = cvpartition(y,'HoldOut',0.2);
Xtr = X(training(cv),:); ytr = y(training(cv));
Xte = X(test(cv),:);     yte = y(test(cv));

%% Baseline FFNN
hidden = [40 20];                      % try [20 10] / [50 25] too
net = patternnet(hidden);
net.performFcn = 'crossentropy';
net.trainFcn   = 'trainscg';
net.divideFcn  = 'dividetrain';        % we already split
net = train(net, Xtr', full(ind2vec(ytr')));

probs = net(Xte')';                    % Ntest x nClasses
[~, yhat] = max(probs, [], 2);
acc = mean(yhat == yte);
fprintf('FFNN accuracy: %.2f%%\n', 100*acc);

figure; confusionchart(yte, yhat);
title('Confusion Matrix – FFNN');

%% SVM comparison (optional)
t = templateSVM('KernelFunction','rbf','Standardize',true);
svmMdl = fitcecoc(Xtr, ytr, 'Learners', t, 'Coding','onevsone');
yhatSVM = predict(svmMdl, Xte);
accSVM = mean(yhatSVM == yte);
fprintf('SVM accuracy:  %.2f%%\n', 100*accSVM);

%% FAR / FRR / EER (one-vs-rest using NN probabilities)
classes = unique(yte);
thrs = linspace(0,1,101);
FAR = zeros(numel(classes), numel(thrs));
FRR = zeros(numel(classes), numel(thrs));
EER = zeros(numel(classes),1);

for c = 1:numel(classes)
    cls = classes(c);
    scores = probs(:, cls);     % posterior for class c
    trueC  = (yte == cls);

    for k = 1:numel(thrs)
        thr = thrs(k);
        predC = scores >= thr;

        TP = sum(predC & trueC);
        FP = sum(predC & ~trueC);
        FN = sum(~predC & trueC);
        TN = sum(~predC & ~trueC);

        FAR(c,k) = FP / max(FP+TN,1);
        FRR(c,k) = FN / max(FN+TP,1);
    end

    [~, iMin] = min(abs(FAR(c,:) - FRR(c,:)));
    EER(c) = mean([FAR(c,iMin), FRR(c,iMin)]);
end
fprintf('Mean EER across users: %.2f%%\n', 100*mean(EER));

figure; 
plot(thrs, mean(FAR,1),'LineWidth',1.5); hold on;
plot(thrs, mean(FRR,1),'LineWidth',1.5);
xlabel('Threshold'); ylabel('Rate'); legend('FAR','FRR'); grid on;
title('Average FAR/FRR vs Threshold');


%% ==== AUTO-SAVE PLOTS & METRICS (intra-session) ====
outDir = fullfile(pwd, 'results');
if ~exist(outDir,'dir'), mkdir(outDir); end
ts = datestr(now,'yyyymmdd_HHMMSS');

% 1) Confusion matrix (recreate into a fresh figure handle)
fig1 = figure('Name','Confusion – FFNN (Intra)');
cm = confusionchart(yte, yhat);
cm.Title = 'Confusion Matrix – FFNN (Intra-session)';
exportgraphics(fig1, fullfile(outDir, ['confusion_ffnn_intrasession_' ts '.png']), 'Resolution', 200);

% 2) FAR/FRR plot (recreate so we have the handle)
fig2 = figure('Name','FAR/FRR – Intra');
plot(thrs, mean(FAR,1),'LineWidth',1.5); hold on;
plot(thrs, mean(FRR,1),'LineWidth',1.5);
xlabel('Threshold'); ylabel('Rate'); legend('FAR','FRR'); grid on;
title('Average FAR/FRR vs Threshold (Intra)');
exportgraphics(fig2, fullfile(outDir, ['farfrr_curve_intrasession_' ts '.png']), 'Resolution', 200);

% 3) Quick metrics file (optional)
fid = fopen(fullfile(outDir, ['metrics_intrasession_' ts '.txt']), 'w');
fprintf(fid,'FFNN accuracy: %.2f%%\n',100*acc);
fprintf(fid,'SVM accuracy : %.2f%%\n',100*accSVM);
fprintf(fid,'Mean EER     : %.2f%%\n',100*mean(EER));
fclose(fid);
