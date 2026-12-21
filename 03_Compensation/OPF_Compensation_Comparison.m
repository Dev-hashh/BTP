
%% =========================================================
% IEEE 14-BUS REACTIVE POWER MANAGEMENT
% OPF-BASED COMPENSATION COMPARISON
% MATLAB + MATPOWER 8.1
%% =========================================================

clc;
clear;
close all;

define_constants;

%% 1. LOAD IEEE 14-BUS SYSTEM

mpc = loadcase('case14');

%% 2. APPLY PROPOSED GENERATOR VOLTAGE SETPOINTS

targetBuses = [6 8];

for k = 1:length(targetBuses)

    idx = find(mpc.gen(:,GEN_BUS) == targetBuses(k) & ...
               mpc.gen(:,GEN_STATUS) > 0);

    if isempty(idx)
        error('Generator not found at Bus %d.',targetBuses(k));
    end

    mpc.gen(idx,VG) = 1.05;

end

%% 3. DEFINE CAPACITOR

capacitorBus = 14;
capacitorMVAr = 6.8;

busIndex = find(mpc.bus(:,BUS_I) == capacitorBus);

if isempty(busIndex)
    error('Capacitor installation bus not found.');
end

%% 4. OPF SETTINGS

mpopt = mpoption( ...
    'verbose',0, ...
    'out.all',0);

%% 5. RUN OPF WITHOUT COMPENSATION

fprintf('\n============================================\n');
fprintf('      OPF COMPENSATION COMPARISON\n');
fprintf('============================================\n');

fprintf('\nRunning OPF without compensation...\n');

baseResults = runopf(mpc,mpopt);

if ~baseResults.success
    error('Uncompensated OPF did not converge.');
end

%% 6. RUN OPF WITH COMPENSATION

compensatedCase = mpc;

% Positive BS represents capacitive injection in MATPOWER.
% This is nominally 6.8 MVAr at 1.0 pu voltage.

compensatedCase.bus(busIndex,BS) = ...
    compensatedCase.bus(busIndex,BS) + capacitorMVAr;

fprintf('Running OPF with %.2f MVAr capacitor at Bus %d...\n', ...
    capacitorMVAr,capacitorBus);

compResults = runopf(compensatedCase,mpopt);

if ~compResults.success
    error('Compensated OPF did not converge.');
end

%% 7. CALCULATE ACTIVE AND REACTIVE LOSSES

basePLoss = sum(baseResults.branch(:,PF) + ...
                baseResults.branch(:,PT));

compPLoss = sum(compResults.branch(:,PF) + ...
                compResults.branch(:,PT));

baseQLoss = sum(baseResults.branch(:,QF) + ...
                baseResults.branch(:,QT));

compQLoss = sum(compResults.branch(:,QF) + ...
                compResults.branch(:,QT));

activeReduction = ...
    (basePLoss-compPLoss)/basePLoss*100;

reactiveReduction = ...
    (baseQLoss-compQLoss)/baseQLoss*100;

%% 8. BUS VOLTAGE COMPARISON

busNumbers = baseResults.bus(:,BUS_I);

baseVoltage = baseResults.bus(:,VM);
compVoltage = compResults.bus(:,VM);

baseVoltageTable = table( ...
    busNumbers, ...
    baseVoltage, ...
    compVoltage, ...
    baseResults.bus(:,VMIN), ...
    baseResults.bus(:,VMAX), ...
    'VariableNames', ...
    {'Bus','Without_Capacitor_pu','With_Capacitor_pu', ...
     'Vmin_pu','Vmax_pu'});

%% 9. GENERATOR COMPARISON

generatorComparison = table( ...
    baseResults.gen(:,GEN_BUS), ...
    baseResults.gen(:,PG), ...
    compResults.gen(:,PG), ...
    baseResults.gen(:,QG), ...
    compResults.gen(:,QG), ...
    baseResults.gen(:,QMIN), ...
    baseResults.gen(:,QMAX), ...
    'VariableNames', ...
    {'Bus','Base_P_MW','Comp_P_MW', ...
     'Base_Q_MVAr','Comp_Q_MVAr','Qmin','Qmax'});

%% 10. VOLTAGE LIMIT CHECKS

baseViolation = ...
    (baseVoltage < baseResults.bus(:,VMIN)-1e-6) | ...
    (baseVoltage > baseResults.bus(:,VMAX)+1e-6);

compViolation = ...
    (compVoltage < compResults.bus(:,VMIN)-1e-6) | ...
    (compVoltage > compResults.bus(:,VMAX)+1e-6);

%% 11. GENERATOR Q-LIMIT CHECKS

baseOnline = baseResults.gen(:,GEN_STATUS) > 0;
compOnline = compResults.gen(:,GEN_STATUS) > 0;

baseQViolation = baseOnline & ...
    ((baseResults.gen(:,QG) < baseResults.gen(:,QMIN)-1e-6) | ...
     (baseResults.gen(:,QG) > baseResults.gen(:,QMAX)+1e-6));

compQViolation = compOnline & ...
    ((compResults.gen(:,QG) < compResults.gen(:,QMIN)-1e-6) | ...
     (compResults.gen(:,QG) > compResults.gen(:,QMAX)+1e-6));

%% 12. DISPLAY RESULTS

fprintf('\n========== OPF LOSS COMPARISON ==========\n');

fprintf('\nActive power losses:\n');
fprintf('Without capacitor: %.6f MW\n',basePLoss);
fprintf('With capacitor   : %.6f MW\n',compPLoss);
fprintf('Change            : %.4f %%\n',activeReduction);

fprintf('\nReactive power losses:\n');
fprintf('Without capacitor: %.6f MVAr\n',baseQLoss);
fprintf('With capacitor   : %.6f MVAr\n',compQLoss);
fprintf('Change            : %.4f %%\n',reactiveReduction);

fprintf('\nBUS VOLTAGE COMPARISON\n');
disp(baseVoltageTable);

fprintf('\nGENERATOR DISPATCH AND REACTIVE POWER\n');
disp(generatorComparison);

fprintf('\nVOLTAGE LIMIT CHECK\n');
fprintf('Base-case violations       : %d\n',sum(baseViolation));
fprintf('Compensated-case violations: %d\n',sum(compViolation));

fprintf('\nGENERATOR Q-LIMIT CHECK\n');
fprintf('Base-case violations       : %d\n',sum(baseQViolation));
fprintf('Compensated-case violations: %d\n',sum(compQViolation));

%% 13. PLOT VOLTAGE COMPARISON

figure('Name','OPF Voltage Comparison');

plot(busNumbers,baseVoltage,'-o','LineWidth',1.5);
hold on;

plot(busNumbers,compVoltage,'-s','LineWidth',1.5);

xlabel('Bus Number');
ylabel('Voltage Magnitude (p.u.)');

title('OPF Voltage Profile: With and Without Compensation');

legend('Without Compensation','With Compensation', ...
       'Location','best');

grid on;
xticks(busNumbers);

%% 14. PLOT POWER LOSS COMPARISON

figure('Name','OPF Power Loss Comparison');

bar([basePLoss compPLoss; baseQLoss compQLoss]);

set(gca,'XTickLabel', ...
    {'Active Loss (MW)','Reactive Loss (MVAr)'});

ylabel('Power Loss');

title('OPF Power Loss Comparison');

legend('Without Compensation','With Compensation', ...
       'Location','best');

grid on;

%% 15. SAVE RESULTS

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

writetable(baseVoltageTable, ...
    fullfile(dataFolder,'OPF_Voltage_Comparison.xlsx'));

writetable(generatorComparison, ...
    fullfile(dataFolder,'OPF_Generator_Comparison.xlsx'));

save(fullfile(dataFolder,'OPF_Compensation_Results.mat'), ...
    'baseResults','compResults','basePLoss','compPLoss', ...
    'baseQLoss','compQLoss','capacitorMVAr','capacitorBus');

saveas(figure(1), ...
    fullfile(graphsFolder,'OPF_Voltage_Comparison.png'));

saveas(figure(2), ...
    fullfile(graphsFolder,'OPF_Loss_Comparison.png'));

fprintf('\n============================================\n');
fprintf('OPF COMPENSATION COMPARISON COMPLETED.\n');
fprintf('============================================\n');

