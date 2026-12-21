
%% =========================================================
% IEEE 14-BUS REACTIVE POWER MANAGEMENT
% PHASE: CAPACITOR SIZING OPTIMIZATION
% TOOL: MATLAB + MATPOWER 8.1
% LOCATION: BUS 14
%% =========================================================

clc;
clear;
close all;

define_constants;

%% 1. LOAD IEEE 14-BUS SYSTEM

mpc = loadcase('case14');

mpopt = mpoption('verbose', 0, 'out.all', 0);

%% 2. DEFINE CAPACITOR RATINGS

capacitorRatings = 0:0.5:10;

numberOfTests = length(capacitorRatings);

%% 3. IDENTIFY BUS 14

targetBus = 14;

busIndex = find(mpc.bus(:, BUS_I) == targetBus);

if isempty(busIndex)
    error('Bus 14 was not found in the system.');
end

%% 4. INITIALIZE RESULT ARRAYS

activeLosses = NaN(numberOfTests,1);
reactiveLosses = NaN(numberOfTests,1);

bus14Voltage = NaN(numberOfTests,1);
minimumVoltage = NaN(numberOfTests,1);
maximumVoltage = NaN(numberOfTests,1);

%% 5. RUN CAPACITOR SIZING SIMULATIONS

fprintf('\n============================================\n');
fprintf('       CAPACITOR SIZING AT BUS 14\n');
fprintf('============================================\n');

for k = 1:numberOfTests

    testCase = mpc;

    capacitorMVAr = capacitorRatings(k);

    % Add capacitor as positive bus shunt susceptance.
    testCase.bus(busIndex, BS) = ...
        testCase.bus(busIndex, BS) + capacitorMVAr;

    % Run AC power flow
    results = runpf(testCase, mpopt);

    if results.success

        activeLosses(k) = ...
            sum(results.branch(:,PF) + results.branch(:,PT));

        reactiveLosses(k) = ...
            sum(results.branch(:,QF) + results.branch(:,QT));

        bus14Voltage(k) = results.bus(busIndex,VM);

        minimumVoltage(k) = min(results.bus(:,VM));

        maximumVoltage(k) = max(results.bus(:,VM));

    else

        fprintf('Power flow failed at %.2f MVAr.\n', ...
            capacitorMVAr);

    end

end

%% 6. CREATE RESULTS TABLE

sizingTable = table( ...
    capacitorRatings', ...
    bus14Voltage, ...
    minimumVoltage, ...
    maximumVoltage, ...
    activeLosses, ...
    reactiveLosses, ...
    'VariableNames', ...
    {'Capacitor_MVAr','Bus14_Voltage_pu', ...
     'Minimum_Voltage_pu','Maximum_Voltage_pu', ...
     'Active_Loss_MW','Reactive_Loss_MVAr'});

fprintf('\nCAPACITOR SIZING RESULTS\n');
disp(sizingTable);

%% 7. IDENTIFY MINIMUM ACTIVE LOSS

validIndices = find(isfinite(activeLosses));

if isempty(validIndices)
    error('No capacitor sizing simulation converged.');
end

[minimumLoss, localIndex] = min(activeLosses(validIndices));

bestIndex = validIndices(localIndex);

bestCapacitor = capacitorRatings(bestIndex);

fprintf('\nOPTIMAL RESULT FROM INITIAL SWEEP\n');
fprintf('Capacitor rating: %.2f MVAr\n', bestCapacitor);
fprintf('Active power loss: %.6f MW\n', minimumLoss);
fprintf('Bus 14 voltage: %.6f pu\n', bus14Voltage(bestIndex));

%% 8. PLOT ACTIVE POWER LOSS

figure('Name','Capacitor Sizing - Active Loss');

plot(capacitorRatings, activeLosses, '-o', ...
    'LineWidth', 1.5, 'MarkerSize', 5);

xlabel('Capacitor Rating (MVAr)');
ylabel('Active Power Loss (MW)');

title('Active Power Loss vs Capacitor Rating at Bus 14');

grid on;

%% 9. PLOT BUS 14 VOLTAGE

figure('Name','Capacitor Sizing - Bus 14 Voltage');

plot(capacitorRatings, bus14Voltage, '-o', ...
    'LineWidth', 1.5, 'MarkerSize', 5);

xlabel('Capacitor Rating (MVAr)');
ylabel('Bus 14 Voltage (p.u.)');

title('Bus 14 Voltage vs Capacitor Rating');

grid on;

%% 10. PLOT REACTIVE POWER LOSS

figure('Name','Capacitor Sizing - Reactive Loss');

plot(capacitorRatings, reactiveLosses, '-o', ...
    'LineWidth', 1.5, 'MarkerSize', 5);

xlabel('Capacitor Rating (MVAr)');
ylabel('Reactive Power Loss (MVAr)');

title('Reactive Power Loss vs Capacitor Rating');

grid on;

%% 11. SAVE RESULTS

projectFolder = fileparts(fileparts(mfilename('fullpath')));

resultsFolder = fullfile(projectFolder,'05_Results');
graphsFolder = fullfile(resultsFolder,'Graphs');
dataFolder = fullfile(resultsFolder,'Data');

if ~exist(graphsFolder,'dir')
    mkdir(graphsFolder);
end

if ~exist(dataFolder,'dir')
    mkdir(dataFolder);
end

writetable(sizingTable, ...
    fullfile(dataFolder,'Capacitor_Sizing_Results.xlsx'));

saveas(figure(1), ...
    fullfile(graphsFolder,'Capacitor_Active_Loss.png'));

saveas(figure(2), ...
    fullfile(graphsFolder,'Capacitor_Bus14_Voltage.png'));

saveas(figure(3), ...
    fullfile(graphsFolder,'Capacitor_Reactive_Loss.png'));

fprintf('\nCAPACITOR SIZING ANALYSIS COMPLETED.\n');
