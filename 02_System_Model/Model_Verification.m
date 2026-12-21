
%% =========================================================
% IEEE 14-BUS MODEL VERIFICATION
% Project: Reactive Power Management
% Tool: MATLAB + MATPOWER
%% =========================================================

clc;
clear;
close all;

define_constants;

%% 1. Load standard IEEE 14-bus case

mpc = loadcase('case14');

fprintf('\n============================================\n');
fprintf('       IEEE 14-BUS MODEL VERIFICATION\n');
fprintf('============================================\n');

%% 2. System information

fprintf('\nSYSTEM DATA\n');

fprintf('Base MVA: %.2f\n', mpc.baseMVA);
fprintf('Number of buses: %d\n', size(mpc.bus,1));
fprintf('Number of generators: %d\n', size(mpc.gen,1));
fprintf('Number of branches: %d\n', size(mpc.branch,1));

%% 3. Total load

totalP = sum(mpc.bus(:,PD));
totalQ = sum(mpc.bus(:,QD));

fprintf('\nTOTAL LOAD\n');
fprintf('Active load: %.4f MW\n', totalP);
fprintf('Reactive load: %.4f MVAr\n', totalQ);

%% 4. Bus data

busTable = array2table(mpc.bus(:, ...
    [BUS_I BUS_TYPE PD QD VM VA VMAX VMIN]), ...
    'VariableNames', ...
    {'Bus','Type','P_Load_MW','Q_Load_MVAr', ...
    'V_Set_pu','Angle_Deg','V_Max','V_Min'});

fprintf('\nBUS DATA\n');
disp(busTable);

%% 5. Generator data

genTable = array2table(mpc.gen(:, ...
    [GEN_BUS PG QG QMAX QMIN VG]), ...
    'VariableNames', ...
    {'Bus','P_Gen_MW','Q_Gen_MVAr', ...
    'Q_Max','Q_Min','V_Set_pu'});

fprintf('\nGENERATOR DATA\n');
disp(genTable);

%% 6. Branch data

branchTable = array2table(mpc.branch(:, ...
    [F_BUS T_BUS BR_R BR_X BR_B RATE_A]), ...
    'VariableNames', ...
    {'From_Bus','To_Bus','Resistance', ...
    'Reactance','Charging','Rate_A_MVA'});

fprintf('\nBRANCH DATA\n');
disp(branchTable);

%% 7. Save verification data

resultsFolder = fullfile(fileparts(mfilename('fullpath')), ...
    '..', '06_Results', 'Data');

if ~exist(resultsFolder,'dir')
    mkdir(resultsFolder);
end

writetable(busTable, fullfile(resultsFolder, ...
    'MATLAB_Bus_Data.xlsx'));

writetable(genTable, fullfile(resultsFolder, ...
    'MATLAB_Generator_Data.xlsx'));

writetable(branchTable, fullfile(resultsFolder, ...
    'MATLAB_Branch_Data.xlsx'));

fprintf('\nVerification tables exported successfully.\n');
fprintf('\nMODEL VERIFICATION DATA COLLECTION COMPLETE.\n');
