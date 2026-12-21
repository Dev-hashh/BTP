
%% =========================================================
%  PROJECT: REACTIVE POWER MANAGEMENT IN POWER SYSTEM
%  SYSTEM : IEEE 14-BUS TEST SYSTEM
%  TOOL   : MATLAB + MATPOWER
%  FILE   : Main_IEEE14.m
%% =========================================================

clc;
clear;
close all;

fprintf('\n');
fprintf('====================================================\n');
fprintf('     IEEE 14-BUS REACTIVE POWER MANAGEMENT\n');
fprintf('          MATLAB / MATPOWER SIMULATION\n');
fprintf('====================================================\n');

%% PHASE 1: PROJECT INITIALIZATION

% Get the folder containing this script
projectFolder = fileparts(mfilename('fullpath'));

% Create results folders if they do not exist
resultsFolder = fullfile(projectFolder, '06_Results');
graphsFolder  = fullfile(resultsFolder, 'Graphs');
dataFolder    = fullfile(resultsFolder, 'Data');

if ~exist(graphsFolder, 'dir')
    mkdir(graphsFolder);
end

if ~exist(dataFolder, 'dir')
    mkdir(dataFolder);
end

fprintf('\nProject folders initialized.\n');

%% PHASE 2: MATPOWER VERIFICATION

% Check whether MATPOWER functions are available
if exist('loadcase', 'file') ~= 2 || ...
   exist('runpf', 'file') ~= 2

    error(['MATPOWER is not available on the MATLAB path. ', ...
           'Add the MATPOWER folder and its subfolders to the path.']);
end

define_constants;

fprintf('MATPOWER functions detected successfully.\n');

%% PHASE 3: LOAD IEEE 14-BUS SYSTEM

mpc = loadcase('case14');

fprintf('\nIEEE 14-BUS SYSTEM LOADED SUCCESSFULLY.\n');

% Display system information
numberOfBuses      = size(mpc.bus, 1);
numberOfGenerators = size(mpc.gen, 1);
numberOfBranches   = size(mpc.branch, 1);
numberOfLoads      = sum(mpc.bus(:, PD) ~= 0);

fprintf('\nSYSTEM INFORMATION\n');
fprintf('------------------------------\n');
fprintf('Number of buses      : %d\n', numberOfBuses);
fprintf('Number of generators : %d\n', numberOfGenerators);
fprintf('Number of branches   : %d\n', numberOfBranches);
fprintf('Number of load buses : %d\n', numberOfLoads);
fprintf('Base power           : %.2f MVA\n', mpc.baseMVA);

%% PHASE 4: BASE-CASE AC POWER FLOW

fprintf('\nRunning uncompensated AC power flow...\n');

mpopt = mpoption('verbose', 1, 'out.all', 0);

results_base = runpf(mpc, mpopt);

if results_base.success ~= 1
    error('Base-case power flow failed to converge.');
end

fprintf('\nBASE-CASE POWER FLOW CONVERGED SUCCESSFULLY.\n');

%% PHASE 5: CALCULATE BASE-CASE RESULTS

% Bus voltage magnitude and angle
busNumbers = results_base.bus(:, BUS_I);
voltagePU  = results_base.bus(:, VM);
angleDeg   = results_base.bus(:, VA);

% Total branch active and reactive losses
activeLossMW = sum(results_base.branch(:, PF) + ...
                   results_base.branch(:, PT));

reactiveLossMVAr = sum(results_base.branch(:, QF) + ...
                       results_base.branch(:, QT));

% Minimum and maximum bus voltages
minimumVoltage = min(voltagePU);
maximumVoltage = max(voltagePU);

fprintf('\n========== BASE-CASE SUMMARY ==========\n');

fprintf('Active power losses   : %.6f MW\n', activeLossMW);
fprintf('Reactive power losses : %.6f MVAr\n', reactiveLossMVAr);
fprintf('Minimum bus voltage   : %.6f pu\n', minimumVoltage);
fprintf('Maximum bus voltage   : %.6f pu\n', maximumVoltage);

%% PHASE 6: DISPLAY BUS VOLTAGE TABLE

voltageTable = table(busNumbers, voltagePU, angleDeg, ...
    'VariableNames', {'Bus_Number', 'Voltage_pu', 'Angle_Deg'});

fprintf('\nBUS VOLTAGE RESULTS\n');
disp(voltageTable);

%% PHASE 7: PLOT BASE-CASE VOLTAGE PROFILE

figure('Name', 'Base Case Voltage Profile');

bar(busNumbers, voltagePU);

xlabel('Bus Number');
ylabel('Voltage Magnitude (p.u.)');
title('IEEE 14-Bus Voltage Profile - Without Compensation');

grid on;
xticks(busNumbers);

saveas(gcf, fullfile(graphsFolder, ...
    'Base_Case_Voltage_Profile.png'));

%% PHASE 8: SAVE BASE-CASE DATA

writetable(voltageTable, ...
    fullfile(dataFolder, 'Base_Case_Voltage_Results.xlsx'));

save(fullfile(dataFolder, 'Base_Case_Results.mat'), ...
    'mpc', 'results_base', 'voltageTable', ...
    'activeLossMW', 'reactiveLossMVAr');

%% PHASE 9: FINAL MESSAGE

fprintf('\n====================================================\n');
fprintf('       BASE-CASE SIMULATION COMPLETED\n');
fprintf('====================================================\n');

fprintf('Voltage graph and result files saved successfully.\n');
fprintf('Results folder: %s\n', resultsFolder);

fprintf('\nNEXT STEP:\n');
fprintf('Verify the MATPOWER model against the Python model.\n');
fprintf('Do not begin capacitor compensation until verification.\n');
