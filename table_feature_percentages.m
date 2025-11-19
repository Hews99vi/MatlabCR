% make_table_feature_percentages.m
% Performance vs percentage of MRMR-selected features for each domain.

load feat_out.mat   % X_time, X_freq, X_combined, y

domains  = {'Time','Freq','Combined'};
Xs       = {X_time, X_freq, X_combined};
percList = [0.25 0.50 0.75 1.00];
hidden   = [40 20];

rows = {};

for d = 1:numel(domains)
    Xd = Xs{d};

    idx = fscmrmr(Xd, y);

    for p = percList
        keepN = max(1, round(p * numel(idx)));
        keep  = idx(1:keepN);
        Xp    = Xd(:, keep);

        [accSingle, eerSingle] = eval_ffnn_domain(Xp, y, hidden, []);
        rows(end+1,:) = {domains{d}, sprintf('%d%%',round(p*100)), accSingle, eerSingle}; %#ok<AGROW>
    end
end

T = cell2table(rows, 'VariableNames', ...
    {'Domain','TopFeaturesPercent','CCR_percent','EER_percent'});

disp(T);
writetable(T, 'table_feature_percentages.csv');
