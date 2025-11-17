% === peek one file raw ===
fp = fullfile(files(1).folder, files(1).name);
R  = readtable(fp);                       % raw, no preprocessing
V  = R{:,1:7};                            % Var1..Var7
figure; plot(V(1:600,1:3)); title('First 600 samples of Var1-3');
legend('Var1','Var2','Var3');
figure; plot(V(1:600,4:6)); title('First 600 samples of Var4-6');
legend('Var4','Var5','Var6');

% magnitudes to guess which is accel (should show a ~1-2 Hz gait)
accMag = sqrt(V(:,1).^2 + V(:,2).^2 + V(:,3).^2);
gyroMag= sqrt(V(:,4).^2 + V(:,5).^2 + V(:,6).^2);
figure; plot(accMag(1:600)); title('Raw magnitude guess (acc?)');
figure; plot(gyroMag(1:600)); title('Raw magnitude guess (gyro?)');
