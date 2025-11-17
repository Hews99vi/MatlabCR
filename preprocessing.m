% preprocessing.m
assert(exist('tables','var')==1 && iscell(tables) && ~isempty(tables), ...
    'Run loaddata and loadcsvs first to create ''tables''.');

fs = 30;                       % ~30–32 Hz
[b,a] = butter(4, 5/(fs/2), 'low');

for i = 1:numel(tables)
    T = tables{i};
    % guard: ensure already standardized
    needed = {'ax','ay','az','gx','gy','gz'};
    assert(all(ismember(needed, T.Properties.VariableNames)), ...
        'tables{%d} not standardized. Run loadcsvs again.', i);

    for colName = needed
        v = T.(colName{1});
        v = fillmissing(v,'linear');
        v = filtfilt(b,a, v);
        s = std(v); if s==0, s=1; end
        v = (v - mean(v)) / s;
        T.(colName{1}) = v;
    end
    tables{i} = T;
end
disp('✅ Data cleaned and normalized successfully.');
