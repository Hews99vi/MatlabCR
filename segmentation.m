% segmentation.m
assert(exist('tables','var')==1, 'Run loaddata, loadcsvs, preprocessing first.');

fs = 30;                 % Hz
winSec  = 4;             % window length 
win     = round(winSec*fs);
overlap = 0.5;           % 50% overlap
step    = round(win*(1-overlap));

allWindows = {};         % each cell: [win x 6] (ax..gz)
allLabels  = [];         % user id per window

for i = 1:numel(tables)
    T = tables{i};
    Xraw = T{:, {'ax','ay','az','gx','gy','gz'}};
    N = size(Xraw,1);
    idx = 1;
    while idx + win - 1 <= N
        allWindows{end+1,1} = Xraw(idx:idx+win-1, :); 
        allLabels(end+1,1)  = fileInfo{i,1};          
        idx = idx + step;
    end
end

fprintf('Windows created: %d\n', numel(allWindows));
save seg_out.mat allWindows allLabels fs win step overlap
