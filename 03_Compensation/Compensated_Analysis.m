
%% =========================================================
% IEEE 14-BUS REACTIVE POWER MANAGEMENT
% FINAL COMPENSATED SYSTEM VERIFICATION
% Capacitor: 6.8 MVAr at Bus 14
%% =========================================================

clc;
clear;
close all;

define_constants;

%% 1. Load IEEE 14-bus system

mpc = loadcase('case14');

%% 2. Define capacitor rating

capacitorBus = 14;
capacitorMVAr = 6.8;

busIndex = find(mpc.bus(:,BUS_I) == capacitorBus);

%% 3. Configure power flow with Q-limit enforcement

mpopt = mpoption( ...
    'verbose', 1, ...
    'out.all', 0, ...
    'pf.enforce_q_lims', 1);

%% 4. Run uncompensated case

baseResults = runpf(mpc,mpopt);

if ~baseResults.success
    error('Uncompensated power flow failed.');
end

%% 5. Run compensated case

compensatedCase = mpc;

compensatedCase.bus(busIndex,BS) = ...
    compensatedCase.bus(busIndex,BS) + capacitorMVAr;

compResults = runpf(compensatedCase,mpopt);

if ~compResults.success
    error('Compensated power flow failed.');
end

%% 6. Calculate power losses

basePLoss = sum(baseResults.branch(:,PF) + ...
                baseResults.branch(:,PT));

baseQLoss = sum(baseResults.branch(:,QF) + ...
                baseResults.branch(:,QT));

compPLoss = sum(compResults.branch(:,PF) + ...
                compResults.branch(:,PT));

compQLoss = sum(compResults.branch(:,QF) + ...
                compResults.branch(:,QT));

%% 7. Calculate voltage profiles

baseVoltage = baseResults.bus(:,VM);
compVoltage = compResults.bus(:,VM);

busNumbers = compResults.bus(:,BUS_I);

baseAngle = baseResults.bus(:,VA);
compAngle = compResults.bus(:,VA);

%% 8. Calculate percentage reductions

activeReduction = ...
    ((basePLoss-compPLoss)/basePLoss)*100;

reactiveReduction = ...
    ((baseQLoss-compQLoss)/baseQLoss)*100;

%% 9. Display comparison

fprintf('\n============================================\n');
fprintf('       FINAL COMPENSATION COMPARISON\n');
fprintf('============================================\n');

fprintf('\nCapacitor rating: %.2f MVAr\n',capacitorMVAr);
fprintf('Installation bus: %d\n',capacitorBus);

fprintf('\nACTIVE POWER LOSSES\n');
fprintf('Without compensation: %.6f MW\n',basePLoss);
fprintf('With compensation    : %.6f MW\n',compPLoss);
fprintf('Reduction            : %.4f %%\n',activeReduction);

fprintf('\nREACTIVE POWER LOSSES\n');
fprintf('Without compensation: %.6f MVAr\n',baseQLoss);
fprintf('With compensation    : %.6f MVAr\n',compQLoss);
fprintf('Reduction            : %.4f %%\n',reactiveReduction);

%% 10. Bus voltage comparison

voltageTable = table( ...
    busNumbers, ...
    baseVoltage, ...
    compVoltage, ...
    baseAngle, ...
    compAngle, ...
    compResults.bus(:,VMIN), ...
    compResults.bus(:,VMAX), ...
    'VariableNames', ...
    {'Bus','Base_Voltage_pu','Compensated_Voltage_pu', ...
     'Base_Angle_Deg','Compensated_Angle_Deg', ...
     'Vmin_pu','Vmax_pu'});

fprintf('\nBUS VOLTAGE COMPARISON\n');
disp(voltageTable);

%% 11. Check voltage limits

voltageViolation = ...
    (compVoltage < compResults.bus(:,VMIN)-1e-6) | ...
    (compVoltage > compResults.bus(:,VMAX)+1e-6);

if any(voltageViolation)
    fprintf('\nWARNING: Voltage limit violations detected.\n');
    disp(busNumbers(voltageViolation));
else
    fprintf('\nAll bus voltages satisfy their specified limits.\n');
end

%% 12. Generator reactive power limit check

generatorTable = table( ...
    compResults.gen(:,GEN_BUS), ...
    compResults.gen(:,QG), ...
    compResults.gen(:,QMIN), ...
    compResults.gen(:,QMAX), ...
    compResults.gen(:,GEN_STATUS), ...
    'VariableNames', ...
    {'Bus','Q_Generation_MVAr','Q_Min','Q_Max','Status'});

fprintf('\nGENERATOR REACTIVE POWER RESULTS\n');
disp(generatorTable);

online = compResults.gen(:,GEN_STATUS) > 0;

qViolation = online & ...
    ((compResults.gen(:,QG) < compResults.gen(:,QMIN)-1e-6) | ...
     (compResults.gen(:,QG) > compResults.gen(:,QMAX)+1e-6));

if any(qViolation)
    fprintf('\nWARNING: Generator Q-limit violations detected.\n');
    disp(generatorTable(qViolation,:));
else
    fprintf('\nGenerator reactive power outputs satisfy Q limits.\n');
end

%% 13. Plot voltage comparison

figure;

plot(busNumbers,baseVoltage,'-o','LineWidth',1.5);
hold on;
plot(busNumbers,compVoltage,'-s','LineWidth',1.5);

xlabel('Bus Number');
ylabel('Voltage Magnitude (p.u.)');

title('IEEE 14-Bus Voltage Profile Comparison');

legend('Without Compensation','With Compensation', ...
       'Location','best');

grid on;
xticks(busNumbers);

%% 14. Save results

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

writetable(voltageTable, ...
    fullfile(dataFolder,'Final_Voltage_Comparison.xlsx'));

writetable(generatorTable, ...
    fullfile(dataFolder,'Generator_Q_Limit_Check.xlsx'));

saveas(gcf,fullfile(graphsFolder, ...
    'Final_Voltage_Comparison.png'));

save(fullfile(dataFolder,'Final_Compensated_Results.mat'), ...
    'baseResults','compResults','capacitorMVAr', ...
    'basePLoss','baseQLoss','compPLoss','compQLoss');

fprintf('\nFINAL COMPENSATED ANALYSIS COMPLETED.\n');
