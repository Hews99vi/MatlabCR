% make_table_hidden_layers.m
% Compare different FFNN hidden layer sizes (combined-domain features).

load feat_out.mat   % X_combined, y

Xc = X_combined;

archs = {
    [10]
    [20]
    [10 8 5]
    [40 20]   % your original baseline, optional
};

names = {'[10]','[20]','[10,8,5]','[40,20]'};

CCR = zeros(numel(archs),1);
EER = zeros(numel(archs),1);

for i = 1:numel(archs)
    [accSingle, eerSingle] = eval_ffnn_domain(Xc, y, archs{i}, []);
    CCR(i) = accSingle;
    EER(i) = eerSingle;
end

T = table(names', CCR, EER, ...
    'VariableNames', {'HiddenLayers','CCR_percent','EER_percent'});

disp(T);
writetable(T, 'table_hidden_layers.csv');
