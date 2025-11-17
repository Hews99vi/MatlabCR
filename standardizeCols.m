function T = standardizeCols(T)
% STANDARDIZECOLS  Correct mapping for this dataset
% Var1 = time, Var2–4 = accelerometer, Var5–7 = gyroscope

if width(T) >= 7
    % Drop the first (time) column
    T = T(:, 2:7);

    % Rename the remaining six columns
    T.Properties.VariableNames = {'ax','ay','az','gx','gy','gz'};
else
    error('Expected at least 7 columns (time + 6 sensor axes).');
end

end
