dataFolder = 'F:\gitt\Dataset ply\Dataset';
files = dir(fullfile(dataFolder, '*.csv'));
tables = cell(numel(files), 1);
fileInfo = cell(numel(files), 2); % to store user ID and session label
