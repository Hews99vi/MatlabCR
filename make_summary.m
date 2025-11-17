% Replace with your printed values if needed
FFNN_Acc_intra = 93.96;    % %
SVM_Acc_intra  = 75.69;    % %
MeanEER_intra  = 2.59;     % %
F2M_Acc        = 74.51;    % %
M2F_Acc        = 79.29;    % %

summary = table(FFNN_Acc_intra,MeanEER_intra,SVM_Acc_intra,F2M_Acc,M2F_Acc);
summary.Properties.VariableNames = {'FFNN_Acc_%','Mean_EER_%','SVM_Acc_%','Session_F2M_Acc_%','Session_M2F_Acc_%'};
disp(summary);
writetable(summary,'summary_results.csv');
