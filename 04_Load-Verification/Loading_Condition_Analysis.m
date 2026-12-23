
%% =========================================================
% PROJECT : REACTIVE POWER MANAGEMENT IN POWER SYSTEM
% SYSTEM  : IEEE 14-BUS TEST SYSTEM
% TOOL    : MATLAB + MATPOWER 8.1
% FILE    : Loading_Condition_Analysis.m
%
% STUDY:
% 80%, 100%, 120% loading
% Without compensation and with 7.4 MVAr at Bus 14
%% =========================================================

clc;
clear;
close all;

define_constants;

fprintf('\n');
fprintf('====================================================\n');
fprintf('       IEEE 14-BUS LOADING CONDITION ANALYSIS\n');
fprintf('====================================================\n');

%% PHASE 1: PROJECT AND RESULTS FOLDERS

scriptFolder  = fileparts(mfilename('fullpath'));
projectFolder = fileparts(scriptFolder);

resultsFolder = fullfile(projectFolder, '05_Results');
graphsFolder  = fullfile(resultsFolder, 'Graphs');
dataFolder    = fullfile(resultsFolder, 'Data');

if ~exist(graphsFolder, 'dir')
    mkdir(graphsFolder);
end

if ~exist(dataFolder, 'dir')
    mkdir(dataFolder);
end

%% PHASE 2: MATPOWER VERIFICATION

if exist('loadcase', 'file') ~= 2 || ...
   exist('runopf', 'file') ~= 2

    error(['MATPOWER is not available. ', ...
           'Add MATPOWER and its subfolders to the MATLAB path.']);
end

fprintf('\nMATPOWER detected successfully.\n');

%% PHASE 3: LOAD IEEE 14-BUS SYSTEM

mpc = loadcase('case14');

fprintf('\nIEEE 14-BUS SYSTEM LOADED.\n');
fprintf('Base power: %.2f MVA\n', mpc.baseMVA);

%% PHASE 4: GENERATOR VOLTAGE SETPOINTS

targetBuses = [6 8];

for k = 1:length(targetBuses)

    idx = find(mpc.gen(:, GEN_BUS) == targetBuses(k) & ...
               mpc.gen(:, GEN_STATUS) > 0);

    if isempty(idx)
        error('Generator not found at Bus %d.', targetBuses(k));
    end

    mpc.gen(idx, VG) = 1.05;

end

fprintf('\nGenerator voltage setpoints applied:\n');
fprintf('Bus 6 = 1.05 p.u.\n');
fprintf('Bus 8 = 1.05 p.u.\n');

%% PHASE 5: STUDY SETTINGS

% Loading multipliers
loadingLevels = [0.80 1.00 1.20];

% Capacitor settings
capacitorBus = 14;
capacitorRating = 7.4;  % MVAr

busIndex = find(mpc.bus(:, BUS_I) == capacitorBus);

if isempty(busIndex)
    error('Capacitor installation bus not found.');
end

% OPF settings - same as fine capacitor sizing script
mpopt = mpoption( ...
    'verbose', 0, ...
    'out.all', 0);

% Store results
nLoading = length(loadingLevels);
nCases = nLoading * 2;

loadingPercent = NaN(nCases, 1);
compensationStatus = cell(nCases, 1);

activeLoss = NaN(nCases, 1);
reactiveBranchEndSum = NaN(nCases, 1);

bus14Voltage = NaN(nCases, 1);
actualCapacitorInjection = NaN(nCases, 1);

minimumVoltage = NaN(nCases, 1);
maximumVoltage = NaN(nCases, 1);

voltageViolations = NaN(nCases, 1);
qLimitViolations = NaN(nCases, 1);

opfSuccessful = false(nCases, 1);

totalLoadMW = NaN(nCases, 1);
totalLoadMVAr = NaN(nCases, 1);

% Matrices for plotting
activeLossPlot = NaN(nLoading, 2);
reactiveLossPlot = NaN(nLoading, 2);
minimumVoltagePlot = NaN(nLoading, 2);
bus14VoltagePlot = NaN(nLoading, 2);

% Store individual OPF solutions
opfResults = cell(nLoading, 2);

%% PHASE 6: RUN LOADING CONDITION ANALYSIS

fprintf('\n====================================================\n');
fprintf('             RUNNING LOADING STUDY\n');
fprintf('====================================================\n');

row = 0;

for i = 1:nLoading

    loadMultiplier = loadingLevels(i);

    fprintf('\n--------------------------------------------\n');
    fprintf('LOADING CONDITION: %.0f%%\n', ...
        loadMultiplier * 100);
    fprintf('--------------------------------------------\n');

    for j = 1:2

        row = row + 1;

        testCase = mpc;

        % Scale active and reactive loads
        testCase.bus(:, PD) = ...
            mpc.bus(:, PD) * loadMultiplier;

        testCase.bus(:, QD) = ...
            mpc.bus(:, QD) * loadMultiplier;

        % Case 1: No additional capacitor
        % Case 2: Add 7.4 MVAr at Bus 14
        if j == 1

            compensationStatus{row} = 'Without Capacitor';
            qCap = 0;

        else

            compensationStatus{row} = 'With 7.4 MVAr Capacitor';
            qCap = capacitorRating;

            testCase.bus(busIndex, BS) = ...
                testCase.bus(busIndex, BS) + qCap;

        end

        loadingPercent(row) = loadMultiplier * 100;

        totalLoadMW(row) = sum(testCase.bus(:, PD));
        totalLoadMVAr(row) = sum(testCase.bus(:, QD));

        fprintf('\nRunning %s...\n', ...
            compensationStatus{row});

        % Run AC optimal power flow
        results = runopf(testCase, mpopt);

        opfResults{i, j} = results;

        if ~results.success

            fprintf('WARNING: OPF did not converge.\n');
            continue;

        end

        opfSuccessful(row) = true;

        %% Active power losses

        activeLoss(row) = ...
            sum(results.branch(:, PF) + results.branch(:, PT));

        %% Reactive branch-end sum
        % This is a branch-end reactive power metric,
        % not necessarily pure reactive dissipation.

        reactiveBranchEndSum(row) = ...
            sum(results.branch(:, QF) + results.branch(:, QT));

        %% Bus 14 voltage

        resultBusIndex = find( ...
            results.bus(:, BUS_I) == capacitorBus);

        if isempty(resultBusIndex)
            error('Bus 14 missing from OPF results.');
        end

        bus14Voltage(row) = ...
            results.bus(resultBusIndex, VM);

        %% Actual capacitor injection

        actualCapacitorInjection(row) = ...
            qCap * bus14Voltage(row)^2;

        %% Minimum and maximum voltage

        minimumVoltage(row) = min(results.bus(:, VM));
        maximumVoltage(row) = max(results.bus(:, VM));

        %% Voltage limit verification

        vViolation = ...
            (results.bus(:, VM) < results.bus(:, VMIN) - 1e-6) | ...
            (results.bus(:, VM) > results.bus(:, VMAX) + 1e-6);

        voltageViolations(row) = sum(vViolation);

        %% Generator reactive power limit verification

        online = results.gen(:, GEN_STATUS) > 0;

        qViolation = online & ...
            ((results.gen(:, QG) < results.gen(:, QMIN) - 1e-6) | ...
             (results.gen(:, QG) > results.gen(:, QMAX) + 1e-6));

        qLimitViolations(row) = sum(qViolation);

        %% Store plot data

        activeLossPlot(i, j) = activeLoss(row);
        reactiveLossPlot(i, j) = reactiveBranchEndSum(row);
        minimumVoltagePlot(i, j) = minimumVoltage(row);
        bus14VoltagePlot(i, j) = bus14Voltage(row);

        fprintf('OPF converged successfully.\n');
        fprintf('Active losses          : %.6f MW\n', activeLoss(row));
        fprintf('Reactive branch-end sum: %.6f MVAr\n', ...
            reactiveBranchEndSum(row));
        fprintf('Bus 14 voltage         : %.6f p.u.\n', ...
            bus14Voltage(row));
        fprintf('Actual capacitor output: %.6f MVAr\n', ...
            actualCapacitorInjection(row));
        fprintf('Minimum voltage        : %.6f p.u.\n', ...
            minimumVoltage(row));
        fprintf('Maximum voltage        : %.6f p.u.\n', ...
            maximumVoltage(row));
        fprintf('Voltage violations     : %d\n', ...
            voltageViolations(row));
        fprintf('Generator Q violations : %d\n', ...
            qLimitViolations(row));

    end

end

%% PHASE 7: CREATE RESULTS TABLE

loadingTable = table( ...
    loadingPercent, ...
    compensationStatus, ...
    totalLoadMW, ...
    totalLoadMVAr, ...
    activeLoss, ...
    reactiveBranchEndSum, ...
    bus14Voltage, ...
    actualCapacitorInjection, ...
    minimumVoltage, ...
    maximumVoltage, ...
    voltageViolations, ...
    qLimitViolations, ...
    opfSuccessful, ...
    'VariableNames', { ...
    'Loading_Percent', ...
    'Compensation', ...
    'Total_Load_MW', ...
    'Total_Load_MVAr', ...
    'Active_Loss_MW', ...
    'Reactive_Branch_End_Sum_MVAr', ...
    'Bus14_Voltage_pu', ...
    'Actual_Capacitor_Injection_MVAr', ...
    'Minimum_Voltage_pu', ...
    'Maximum_Voltage_pu', ...
    'Voltage_Violations', ...
    'Generator_Q_Limit_Violations', ...
    'OPF_Success'});

fprintf('\n====================================================\n');
fprintf('             LOADING STUDY RESULTS\n');
fprintf('====================================================\n');

disp(loadingTable);

%% PHASE 8: PLOT ACTIVE POWER LOSSES

figure('Name', 'Active Loss Loading Comparison');

bar(loadingLevels * 100, activeLossPlot);

xlabel('Loading Condition (%)');
ylabel('Active Power Loss (MW)');
title('Active Power Loss Under Different Loading Conditions');

legend('Without Capacitor', 'With 7.4 MVAr Capacitor', ...
    'Location', 'best');

xticks(loadingLevels * 100);
grid on;

exportgraphics(gcf, ...
    fullfile(graphsFolder, 'Loading_Active_Loss_Comparison.png'), ...
    'Resolution', 300);

%% PHASE 9: PLOT REACTIVE BRANCH-END SUM

figure('Name', 'Reactive Branch End Sum Comparison');

bar(loadingLevels * 100, reactiveLossPlot);

xlabel('Loading Condition (%)');
ylabel('Reactive Branch-End Sum (MVAr)');
title('Reactive Branch-End Sum Under Different Loading Conditions');

legend('Without Capacitor', 'With 7.4 MVAr Capacitor', ...
    'Location', 'best');

xticks(loadingLevels * 100);
grid on;

exportgraphics(gcf, ...
    fullfile(graphsFolder, 'Loading_Reactive_Branch_End_Sum.png'), ...
    'Resolution', 300);

%% PHASE 10: PLOT MINIMUM BUS VOLTAGE

figure('Name', 'Minimum Voltage Loading Comparison');

plot(loadingLevels * 100, minimumVoltagePlot(:,1), ...
    '-o', 'LineWidth', 1.5, 'MarkerSize', 7);

hold on;

plot(loadingLevels * 100, minimumVoltagePlot(:,2), ...
    '-s', 'LineWidth', 1.5, 'MarkerSize', 7);

yline(0.94, '--r', 'Lower Voltage Limit');

xlabel('Loading Condition (%)');
ylabel('Minimum Bus Voltage (p.u.)');
title('Minimum Bus Voltage Under Different Loading Conditions');

legend('Without Capacitor', 'With 7.4 MVAr Capacitor', ...
    'Location', 'best');

xticks(loadingLevels * 100);
grid on;
hold off;

exportgraphics(gcf, ...
    fullfile(graphsFolder, 'Loading_Minimum_Voltage.png'), ...
    'Resolution', 300);

%% PHASE 11: PLOT BUS 14 VOLTAGE

figure('Name', 'Bus 14 Voltage Loading Comparison');

plot(loadingLevels * 100, bus14VoltagePlot(:,1), ...
    '-o', 'LineWidth', 1.5, 'MarkerSize', 7);

hold on;

plot(loadingLevels * 100, bus14VoltagePlot(:,2), ...
    '-s', 'LineWidth', 1.5, 'MarkerSize', 7);

xlabel('Loading Condition (%)');
ylabel('Bus 14 Voltage (p.u.)');
title('Bus 14 Voltage Under Different Loading Conditions');

legend('Without Capacitor', 'With 7.4 MVAr Capacitor', ...
    'Location', 'best');

xticks(loadingLevels * 100);
grid on;
hold off;

exportgraphics(gcf, ...
    fullfile(graphsFolder, 'Loading_Bus14_Voltage.png'), ...
    'Resolution', 300);

%% PHASE 12: SAVE RESULTS

writetable(loadingTable, ...
    fullfile(dataFolder, 'Loading_Condition_Analysis.xlsx'));

save(fullfile(dataFolder, 'Loading_Condition_Analysis.mat'), ...
    'loadingTable', ...
    'loadingLevels', ...
    'capacitorRating', ...
    'capacitorBus', ...
    'opfResults', ...
    'activeLossPlot', ...
    'reactiveLossPlot', ...
    'minimumVoltagePlot', ...
    'bus14VoltagePlot');

%% PHASE 13: FINAL SUMMARY

fprintf('\n====================================================\n');
fprintf('       LOADING CONDITION ANALYSIS COMPLETED\n');
fprintf('====================================================\n');

fprintf('\nOPF successful cases: %d out of %d\n', ...
    sum(opfSuccessful), nCases);

fprintf('\nResults saved in:\n%s\n', resultsFolder);

fprintf('\nGenerated graphs:\n');
fprintf('1. Loading_Active_Loss_Comparison.png\n');
fprintf('2. Loading_Reactive_Branch_End_Sum.png\n');
fprintf('3. Loading_Minimum_Voltage.png\n');
fprintf('4. Loading_Bus14_Voltage.png\n');

fprintf('\nExcel results:\n');
fprintf('Loading_Condition_Analysis.xlsx\n');

fprintf('\n====================================================\n');
