
%% =========================================================
% IEEE 14-BUS REACTIVE POWER MANAGEMENT
% FINAL OPF CANDIDATE COMPARISON
% MATPOWER 8.1
%
% Cases:
% 1. Without capacitor
% 2. 7.4 MVAr capacitor at Bus 14
% 3. 8.0 MVAr capacitor at Bus 14
%% =========================================================

clc;
clear;
close all;

define_constants;

%% 1. LOAD IEEE 14-BUS SYSTEM

mpc = loadcase('case14');

%% 2. GENERATOR VOLTAGE SETPOINTS

targetBuses = [6 8];

for k = 1:length(targetBuses)

    idx = find(mpc.gen(:,GEN_BUS) == targetBuses(k) & ...
               mpc.gen(:,GEN_STATUS) > 0);

    if isempty(idx)
        error('Generator not found at Bus %d.',targetBuses(k));
    end

    mpc.gen(idx,VG) = 1.05;

end

%% 3. COMPARISON SETTINGS

capacitorBus = 14;

capacitorRatings = [0 7.4 8.0];

caseNames = { ...
    'Without Compensation'; ...
    '7.4 MVAr'; ...
    '8.0 MVAr'};

nCases = length(capacitorRatings);

busIndex = find(mpc.bus(:,BUS_I) == capacitorBus);

if isempty(busIndex)
    error('Capacitor bus not found.');
end

%% 4. INITIALIZE RESULT ARRAYS

activeLoss = NaN(nCases,1);
reactiveLoss = NaN(nCases,1);

bus14Voltage = NaN(nCases,1);
actualInjection = NaN(nCases,1);

minimumVoltage = NaN(nCases,1);
maximumVoltage = NaN(nCases,1);

voltageViolations = NaN(nCases,1);
qViolations = NaN(nCases,1);

opfSuccessful = false(nCases,1);

voltageProfiles = NaN(size(mpc.bus,1),nCases);

generatorP = NaN(size(mpc.gen,1),nCases);
generatorQ = NaN(size(mpc.gen,1),nCases);

%% 5. OPF SETTINGS

mpopt = mpoption( ...
    'verbose',0, ...
    'out.all',0);

%% 6. RUN THREE OPF CASES

fprintf('\n============================================\n');
fprintf('      FINAL OPF CANDIDATE COMPARISON\n');
fprintf('============================================\n');

for k = 1:nCases

    testCase = mpc;

    qCap = capacitorRatings(k);

    % Add capacitor susceptance at Bus 14
    testCase.bus(busIndex,BS) = ...
        testCase.bus(busIndex,BS) + qCap;

    fprintf('\nRunning case: %s\n',caseNames{k});

    results = runopf(testCase,mpopt);

    if ~results.success

        fprintf('OPF failed for %s.\n',caseNames{k});
        continue;

    end

    opfSuccessful(k) = true;

    %% Active and reactive power losses

    activeLoss(k) = ...
        sum(results.branch(:,PF) + results.branch(:,PT));

    reactiveLoss(k) = ...
        sum(results.branch(:,QF) + results.branch(:,QT));

    %% Voltage results

    voltageProfiles(:,k) = results.bus(:,VM);

    bus14Voltage(k) = results.bus(busIndex,VM);

    minimumVoltage(k) = min(results.bus(:,VM));

    maximumVoltage(k) = max(results.bus(:,VM));

    actualInjection(k) = qCap * bus14Voltage(k)^2;

    %% Voltage limit verification

    vViolation = ...
        (results.bus(:,VM) < results.bus(:,VMIN)-1e-6) | ...
        (results.bus(:,VM) > results.bus(:,VMAX)+1e-6);

    voltageViolations(k) = sum(vViolation);

    %% Generator reactive power verification

    online = results.gen(:,GEN_STATUS) > 0;

    qViolation = online & ...
        ((results.gen(:,QG) < results.gen(:,QMIN)-1e-6) | ...
         (results.gen(:,QG) > results.gen(:,QMAX)+1e-6));

    qViolations(k) = sum(qViolation);

    %% Generator dispatch

    generatorP(:,k) = results.gen(:,PG);
    generatorQ(:,k) = results.gen(:,QG);

    fprintf('OPF converged successfully.\n');

end

%% 7. CHECK ALL CASES

if any(~opfSuccessful)

    error('At least one OPF case failed. Check the results.');

end

%% 8. CREATE COMPARISON TABLE

comparisonTable = table( ...
    capacitorRatings', ...
    activeLoss, ...
    reactiveLoss, ...
    bus14Voltage, ...
    actualInjection, ...
    minimumVoltage, ...
    maximumVoltage, ...
    voltageViolations, ...
    qViolations, ...
    opfSuccessful, ...
    'VariableNames',{ ...
    'Capacitor_MVAr', ...
    'Active_Loss_MW', ...
    'Reactive_Loss_MVAr', ...
    'Bus14_Voltage_pu', ...
    'Actual_Injection_MVAr', ...
    'Minimum_Voltage_pu', ...
    'Maximum_Voltage_pu', ...
    'Voltage_Violations', ...
    'Q_Limit_Violations', ...
    'OPF_Success'});

fprintf('\n============================================\n');
fprintf('          FINAL COMPARISON TABLE\n');
fprintf('============================================\n');

disp(comparisonTable);

%% 9. CALCULATE LOSS REDUCTIONS

baseActive = activeLoss(1);
baseReactive = reactiveLoss(1);

activeReduction = ...
    (baseActive-activeLoss)./baseActive*100;

reactiveReduction = ...
    (baseReactive-reactiveLoss)./baseReactive*100;

reductionTable = table( ...
    caseNames, ...
    activeReduction, ...
    reactiveReduction, ...
    'VariableNames',{ ...
    'Operating_Case', ...
    'Active_Loss_Reduction_Percent', ...
    'Reactive_Loss_Reduction_Percent'});

fprintf('\n============================================\n');
fprintf('             LOSS REDUCTIONS\n');
fprintf('============================================\n');

disp(reductionTable);

%% 10. VOLTAGE PROFILE COMPARISON

busNumbers = results.bus(:,BUS_I);

figure('Name','Final OPF Voltage Profile Comparison');

plot(busNumbers,voltageProfiles(:,1),'-o', ...
    'LineWidth',1.5,'MarkerSize',5);

hold on;

plot(busNumbers,voltageProfiles(:,2),'-s', ...
    'LineWidth',1.5,'MarkerSize',5);

plot(busNumbers,voltageProfiles(:,3),'-^', ...
    'LineWidth',1.5,'MarkerSize',5);

yline(0.94,'--r','Minimum Limit');
yline(1.06,'--r','Maximum Limit');

xlabel('Bus Number');
ylabel('Voltage Magnitude (p.u.)');

title('IEEE 14-Bus Final OPF Voltage Comparison');

legend(caseNames,'Location','best');

grid on;
hold off;

%% 11. ACTIVE LOSS COMPARISON

figure('Name','Final OPF Active Loss Comparison');

bar(activeLoss);

xticklabels(caseNames);

ylabel('Active Power Loss (MW)');

title('Active Power Loss Comparison');

grid on;

%% 12. REACTIVE LOSS COMPARISON

figure('Name','Final OPF Reactive Loss Comparison');

bar(reactiveLoss);

xticklabels(caseNames);

ylabel('Reactive Power Loss (MVAr)');

title('Reactive Power Loss Comparison');

grid on;

%% 13. BUS 14 VOLTAGE COMPARISON

figure('Name','Bus 14 Voltage Comparison');

bar(bus14Voltage);

xticklabels(caseNames);

ylabel('Bus 14 Voltage (p.u.)');

title('Bus 14 Voltage Under Different Compensation Cases');

grid on;

%% 14. GENERATOR DISPATCH TABLE

generatorBus = mpc.gen(:,GEN_BUS);

generatorTable = table( ...
    generatorBus, ...
    generatorP(:,1), ...
    generatorP(:,2), ...
    generatorP(:,3), ...
    generatorQ(:,1), ...
    generatorQ(:,2), ...
    generatorQ(:,3), ...
    'VariableNames',{ ...
    'Generator_Bus', ...
    'Base_P_MW', ...
    'P_7_4_MW', ...
    'P_8_0_MW', ...
    'Base_Q_MVAr', ...
    'Q_7_4_MVAr', ...
    'Q_8_0_MVAr'});

fprintf('\n============================================\n');
fprintf('           GENERATOR DISPATCH\n');
fprintf('============================================\n');

disp(generatorTable);

%% 15. FINAL FEASIBILITY CHECK

allVoltageFeasible = all(voltageViolations == 0);

allQFeasible = all(qViolations == 0);

fprintf('\n============================================\n');
fprintf('             FEASIBILITY CHECK\n');
fprintf('============================================\n');

fprintf('Voltage constraints satisfied: %d\n', ...
    allVoltageFeasible);

fprintf('Generator Q limits satisfied: %d\n', ...
    allQFeasible);

%% 16. SAVE RESULTS

scriptFolder = fileparts(mfilename('fullpath'));

projectFolder = fileparts(scriptFolder);

resultsFolder = fullfile(projectFolder,'05_Results');

graphsFolder = fullfile(resultsFolder,'Graphs');

dataFolder = fullfile(resultsFolder,'Data');

if ~exist(graphsFolder,'dir')
    mkdir(graphsFolder);
end

if ~exist(dataFolder,'dir')
    mkdir(dataFolder);
end

writetable(comparisonTable, ...
    fullfile(dataFolder,'OPF_Final_Comparison.xlsx'));

writetable(reductionTable, ...
    fullfile(dataFolder,'OPF_Loss_Reductions.xlsx'));

writetable(generatorTable, ...
    fullfile(dataFolder,'OPF_Generator_Dispatch_Comparison.xlsx'));

save(fullfile(dataFolder,'OPF_Final_Comparison.mat'), ...
    'comparisonTable','reductionTable', ...
    'generatorTable','voltageProfiles', ...
    'generatorP','generatorQ');

%% Save figures

figures = findall(groot,'Type','figure');

for k = 1:length(figures)

    figureName = get(figures(k),'Name');

    if isempty(figureName)
        figureName = sprintf('Figure_%d',k);
    end

    safeName = regexprep(figureName,'[^a-zA-Z0-9_]','_');

    exportgraphics(figures(k), ...
        fullfile(graphsFolder,[safeName '.png']), ...
        'Resolution',300);

end

fprintf('\n============================================\n');
fprintf(' FINAL OPF CANDIDATE COMPARISON COMPLETED\n');
fprintf('============================================\n');

fprintf('\nResults saved in:\n%s\n',resultsFolder);
