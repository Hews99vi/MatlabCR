% loadcsvs.m  (run after loaddata.m created `files`, `tables`, `fileInfo`)
for i = 1:numel(files)
    filePath = fullfile(files(i).folder, files(i).name);
    [~, baseName, ~] = fileparts(files(i).name);

    % parse user/session from U#NW_FD or U#NW_MD
    tokens = regexp(baseName, '^U(\d+)NW_([FM])D$', 'tokens', 'once');
    assert(~isempty(tokens), 'Unexpected filename: %s', baseName);
    userID = str2double(tokens{1});
    sessionLetter = tokens{2};

    % robust CSV read
    try
        opts = detectImportOptions(filePath,'NumHeaderLines',0);
        T = readtable(filePath, opts);
    catch
        T = readtable(filePath);
    end

    % ===== NEW: map whatever headers exist to ax ay az gx gy gz =====
    T = standardizeCols(T);

    tables{i}     = T;          % table (now with ax..gz)
    fileInfo{i,1} = userID;
    fileInfo{i,2} = sessionLetter;
end
