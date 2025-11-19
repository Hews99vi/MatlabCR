function [accSingle, eerSingle, accK, eerK] = eval_ffnn_domain(Xdom, y, hiddenSizes, kList)
% Evaluate FFNN on one feature domain.
% Xdom        : feature matrix for one domain
% y           : labels
% hiddenSizes : e.g. [40 20]
% kList       : e.g. [3 4 5]  (empty [] => skip K-fold)

if nargin < 3 || isempty(hiddenSizes)
    hiddenSizes = [40 20];
end
if nargin < 4
    kList = [3 4 5];
end

% ---------- single 80/20 split ----------
cv = cvpartition(y,'HoldOut',0.2);
Xtr = Xdom(training(cv),:); ytr = y(training(cv));
Xte = Xdom(test(cv),:);     yte = y(test(cv));

[accSingle, eerSingle] = train_once(Xtr, ytr, Xte, yte, hiddenSizes);

% ---------- K-fold ----------
if isempty(kList)
    accK = [];
    eerK = [];
    return;
end

accK = zeros(numel(kList),1);
eerK = zeros(numel(kList),1);

for i = 1:numel(kList)
    k = kList(i);
    cvK = cvpartition(y,'KFold',k);
    accs = zeros(k,1);
    eers = zeros(k,1);

    for fold = 1:k
        Xtr = Xdom(training(cvK,fold),:);
        ytr = y(training(cvK,fold));
        Xte = Xdom(test(cvK,fold),:);
        yte = y(test(cvK,fold));

        [accs(fold), eers(fold)] = train_once(Xtr,ytr,Xte,yte,hiddenSizes);
    end

    accK(i) = mean(accs);
    eerK(i) = mean(eers);
end
end

% ===== local helper (not a separate file) =====
function [acc, eerMean] = train_once(Xtr,ytr,Xte,yte,hiddenSizes)
net = patternnet(hiddenSizes);
net.performFcn = 'crossentropy';
net.trainFcn   = 'trainscg';
net.divideFcn  = 'dividetrain';

net = train(net, Xtr', full(ind2vec(ytr')));

probs = net(Xte')';
[~, yhat] = max(probs,[],2);
acc = mean(yhat==yte) * 100;   % percentage

% ----- EER (one-vs-rest averaged over classes) -----
classes = unique(yte);
thrs = linspace(0,1,101);
FAR = zeros(numel(classes), numel(thrs));
FRR = zeros(numel(classes), numel(thrs));

for c = 1:numel(classes)
    cls   = classes(c);
    scores = probs(:,cls);
    trueC  = (yte==cls);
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
end

eerPerClass = zeros(numel(classes),1);
for c = 1:numel(classes)
    [~,idx] = min(abs(FAR(c,:)-FRR(c,:)));
    eerPerClass(c) = mean([FAR(c,idx), FRR(c,idx)]);
end
eerMean = mean(eerPerClass) * 100;
end
