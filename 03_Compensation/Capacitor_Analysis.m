
%% =========================================================
% PROJECT: REACTIVE POWER MANAGEMENT
% SYSTEM : IEEE 14-BUS TEST SYSTEM
% PHASE  : REACTIVE POWER COMPENSATION ANALYSIS
% TOOL   : MATLAB + MATPOWER 8.1
% FILE   : Capacitor_Analysis.m
%% =========================================================

clc;
clear;
close all;

define_constants;

%% 1. LOAD IEEE 14-BUS SYSTEM

mpc = loadcase('case14');

fprintf('\n============================================\n');
fprintf('      REACTIVE POWER COMPENSATION STUDY\n');
fprintf('============================================\n');

%% 2. RUN UNCOMPENSATED BASE CASE

mpopt = mpoption('verbose', 0, 'out.all', 0);

baseResults = runpf(mpc, mpopt);

if ~baseResults.success
    error('Base-case power flow did not converge.');
end

baseVoltage = baseResults.bus(:, VM);

basePLoss = sum(baseResults.branch(:, PF) + ...
                baseResults.branch(:, PT));

baseQLoss = sum(baseResults.branch(:, QF) + ...
                baseResults.branch(:, QT));

fprintf('\nBASE CASE RESULTS\n');
fprintf('Active losses   : %.6f MW\n', basePLoss);
fprintf('Reactive losses : %.6f MVAr\n', baseQLoss);

%% 3. IDENTIFY CANDIDATE LOAD BUSES

% Candidate buses are load buses without online generators.
onlineGenBuses = unique(mpc.gen(mpc.gen(:, GEN_STATUS) > 0, GEN_BUS));

loadBuses = mpc.bus(mpc.bus(:, PD) > 0 | ...
                    mpc.bus(:, QD) > 0, BUS_I);

candidateBuses = setdiff(loadBuses, onlineGenBuses);

fprintf('\nCANDIDATE CAPACITOR LOCATIONS\n');
disp(candidateBuses');

%% 4. TEST 1 MVAr CAPACITOR AT EACH CANDIDATE BUS

capacitorSize = 1;  % MVAr at nominal voltage

numberOfCandidates = length(candidateBuses);

voltageImprovement = zeros(numberOfCandidates, 1);
activeLosses = zeros(numberOfCandidates, 1);
reactiveLosses = zeros(numberOfCandidates, 1);
busVoltage = zeros(numberOfCandidates, 1);

for k = 1:numberOfCandidates

    testCase = mpc;

    selectedBus = candidateBuses(k);

    % MATPOWER BS is positive for capacitive reactive injection.
    busIndex = find(testCase.bus(:, BUS_I) == selectedBus);

    testCase.bus(busIndex, BS) = ...
        testCase.bus(busIndex, BS) + capacitorSize;

    % Run compensated power flow
    testResults = runpf(testCase, mpopt);

    if testResults.success

        activeLosses(k) = ...
            sum(testResults.branch(:, PF) + ...
                testResults.branch(:, PT));

        reactiveLosses(k) = ...
            sum(testResults.branch(:, QF) + ...
                testResults.branch(:, QT));

        busVoltage(k) = testResults.bus(busIndex, VM);

        voltageImprovement(k) = ...
            busVoltage(k) - baseVoltage(busIndex);

    else

        activeLosses(k) = NaN;
        reactiveLosses(k) = NaN;
        busVoltage(k) = NaN;
        voltageImprovement(k) = NaN;

    end

end

%% 5. DISPLAY COMPARISON TABLE

resultsTable = table( ...
    candidateBuses, ...
    busVoltage, ...
    voltageImprovement, ...
    activeLosses, ...
    reactiveLosses, ...
    'VariableNames', ...
    {'Bus','Voltage_pu','Voltage_Improvement_pu', ...
     'Active_Loss_MW','Reactive_Loss_MVAr'});

fprintf('\nCAPACITOR LOCATION ANALYSIS RESULTS\n');
disp(resultsTable);

%% 6. IDENTIFY MOST PROMISING LOCATION

validResults = find(isfinite(activeLosses));

if isempty(validResults)
    error('No capacitor test case converged.');
end

[~, localIndex] = min(activeLosses(validResults));

bestIndex = validResults(localIndex);
bestBus = candidateBuses(bestIndex);

fprintf('\nMOST PROMISING BUS BASED ON ACTIVE LOSS\n');
fprintf('Bus number: %d\n', bestBus);

%% 7. PLOT VOLTAGE IMPROVEMENT

figure('Name','Capacitor Voltage Improvement');

bar(candidateBuses, voltageImprovement);

xlabel('Candidate Bus Number');
ylabel('Voltage Improvement (p.u.)');

title('Voltage Improvement with 1 MVAr Capacitor');

grid on;
xticks(candidateBuses);

%% 8. PLOT ACTIVE POWER LOSSES

figure('Name','Active Loss Comparison');

bar(candidateBuses, activeLosses);

xlabel('Candidate Bus Number');
ylabel('Active Power Loss (MW)');

title('Active Power Loss after Capacitor Installation');

grid on;
xticks(candidateBuses);

%% 9. SAVE RESULTS

projectFolder = fileparts(fileparts(mfilename('fullpath')));

resultsFolder = fullfile(projectFolder, ...
                         '05_Results');

graphsFolder = fullfile(resultsFolder, 'Graphs');
dataFolder = fullfile(resultsFolder, 'Data');

if ~exist(graphsFolder, 'dir')
    mkdir(graphsFolder);
end

if ~exist(dataFolder, 'dir')
    mkdir(dataFolder);
end

writetable(resultsTable, ...
    fullfile(dataFolder, 'Capacitor_Location_Analysis.xlsx'));

saveas(figure(1), ...
    fullfile(graphsFolder, 'Voltage_Improvement.png'));

saveas(figure(2), ...
    fullfile(graphsFolder, 'Active_Loss_Comparison.png'));

fprintf('\n============================================\n');
fprintf('CAPACITOR LOCATION ANALYSIS COMPLETED.\n');
fprintf('============================================\n');
