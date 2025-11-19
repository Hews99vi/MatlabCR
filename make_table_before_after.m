% make_table_before_after.m
% Builds CSV for the big before/after optimisation table.

load feat_out.mat    % gives X_time, X_freq, X_combined, y

domains = {'Time','Freq','Combined'};
Xs      = {X_time, X_freq, X_combined};

kList   = [3 4 5];
hidden  = [40 20];

results = {};

for d = 1:numel(domains)
    Xd = Xs{d};

    % ----- BEFORE optimisation (all features) -----
    [accSingleB, eerSingleB, accKB, eerKB] = eval_ffnn_domain(Xd, y, hidden, kList);

    % ----- AFTER optimisation (MRMR, 60%) -----
    idx = fscmrmr(Xd, y);
    keep = idx(1:round(0.6*numel(idx)));
    Xd_opt = Xd(:, keep);

    [accSingleA, eerSingleA, accKA, eerKA] = eval_ffnn_domain(Xd_opt, y, hidden, kList);

    % single split rows
    results(end+1,:) = {domains{d}, 'Before, single', accSingleB, eerSingleB}; %#ok<AGROW>
    results(end+1,:) = {domains{d}, 'After, single',  accSingleA, eerSingleA}; %#ok<AGROW>

    % K-fold rows
    for i = 1:numel(kList)
        k = kList(i);
        results(end+1,:) = {domains{d}, sprintf('Before, %d-fold',k), accKB(i), eerKB(i)}; %#ok<AGROW>
        results(end+1,:) = {domains{d}, sprintf('After, %d-fold',k),  accKA(i), eerKA(i)}; %#ok<AGROW>
    end
end

T = cell2table(results, 'VariableNames', ...
    {'Domain','Evaluation','CCR_percent','EER_percent'});

disp(T);
writetable(T, 'table_before_after_domains.csv');
