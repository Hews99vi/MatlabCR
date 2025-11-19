clc; clear; close all;
disp('🚀 Starting full pipeline execution...');

%% 1. Load & Read Data
disp('Step 1: Loading dataset info...');
loaddata;

disp('Step 2: Reading and standardising CSV files...');
loadscsvs;

%% 2. Preprocessing
disp('Step 3: Cleaning and normalising signals...');
preprocessing;

%% 3. Segmentation
disp('Step 4: Segmenting data into windows...');
segmentation;

%% 4. Feature Extraction
disp('Step 5: Extracting features...');
features;

%% 5. Train and Evaluate (Intra-session)
disp('Step 6: Training and evaluating intra-session models...');
train_eval;

%% 6. Cross-Session (F→M)
disp('Step 7: Evaluating cross-session (F→M)...');
session_split;

%% 7. Cross-Session (M→F)
disp('Step 8: Evaluating cross-session (M→F)...');
session_split_reverse;

%% 8. Optimization tables (NEW)
disp('Step 9: Generating optimisation tables...');
make_table_before_after;        % before/after + K-fold, per domain
make_table_hidden_layers;       % hidden layer tuning results
make_table_feature_percentages; % feature percentage comparison

%% 9. Summary
disp('Step 10: Compiling summary metrics...');
make_summary;

disp('✅ All steps completed successfully! Results saved in:');
disp('   - summary_results.csv');
disp('   - per_user_metrics_session_F2M.csv');
disp('   - per_user_metrics_session_M2F.csv');
disp('   - table_before_after_domains.csv');
disp('   - table_hidden_layers.csv');
disp('   - table_feature_percentages.csv');
disp('   - confusion / FAR-FRR plots in Dataset folder.');
