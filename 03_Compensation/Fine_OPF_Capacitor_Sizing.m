
%% =========================================================
% IEEE 14-BUS REACTIVE POWER MANAGEMENT
% FINE OPF CAPACITOR SIZING
% MATPOWER 8.1
% Capacitor location: Bus 14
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

%% 3. CAPACITOR LOCATION

capacitorBus = 14;

busIndex = find(mpc.bus(:,BUS_I) == capacitorBus);

%% 4. FINE CAPACITOR RATINGS

capacitorRatings = 7:0.1:8.5;

n = length(capacitorRatings);

activeLosses = NaN(n,1);
reactiveLosses = NaN(n,1);

bus14Voltage = NaN(n,1);
actualCapacitorInjection = NaN(n,1);

minimumVoltage = NaN(n,1);
maximumVoltage = NaN(n,1);

voltageViolations = NaN(n,1);
qViolations = NaN(n,1);

opfSuccessful = false(n,1);

%% 5. OPF SETTINGS

mpopt = mpoption( ...
    'verbose',0, ...
    'out.all',0);

%% 6. RUN FINE OPF SWEEP

fprintf('\n============================================\n');
fprintf('       FINE OPF CAPACITOR SIZING\n');
fprintf('============================================\n');

for k = 1:n

    testCase = mpc;

    qCap = capacitorRatings(k);

    testCase.bus(busIndex,BS) = ...
        testCase.bus(busIndex,BS) + qCap;

    results = runopf(testCase,mpopt);

    if results.success

        opfSuccessful(k) = true;

        activeLosses(k) = ...
            sum(results.branch(:,PF) + results.branch(:,PT));

        reactiveLosses(k) = ...
            sum(results.branch(:,QF) + results.branch(:,QT));

        bus14Voltage(k) = results.bus(busIndex,VM);

        % Actual reactive injection of the shunt at solved voltage
        actualCapacitorInjection(k) = ...
            qCap * bus14Voltage(k)^2;

        minimumVoltage(k) = min(results.bus(:,VM));

        maximumVoltage(k) = max(results.bus(:,VM));

        vViolation = ...
            (results.bus(:,VM) < results.bus(:,VMIN)-1e-6) | ...
            (results.bus(:,VM) > results.bus(:,VMAX)+1e-6);

        voltageViolations(k) = sum(vViolation);

        online = results.gen(:,GEN_STATUS) > 0;

        qViolation = online & ...
            ((results.gen(:,QG) < results.gen(:,QMIN)-1e-6) | ...
             (results.gen(:,QG) > results.gen(:,QMAX)+1e-6));

        qViolations(k) = sum(qViolation);

    else

        fprintf('OPF failed at %.2f MVAr.\n',qCap);

    end

end

%% 7. CREATE RESULTS TABLE

fineTable = table( ...
    capacitorRatings', ...
    activeLosses, ...
    reactiveLosses, ...
    bus14Voltage, ...
    actualCapacitorInjection, ...
    minimumVoltage, ...
    maximumVoltage, ...
    voltageViolations, ...
    qViolations, ...
    opfSuccessful, ...
    'VariableNames', ...
    {'Capacitor_MVAr','Active_Loss_MW', ...
    'Reactive_Loss_MVAr','Bus14_Voltage_pu', ...
    'Actual_Capacitor_Injection_MVAr', ...
    'Minimum_Voltage_pu','Maximum_Voltage_pu', ...
    'Voltage_Violations','Q_Limit_Violations', ...
    'OPF_Success'});

fprintf('\nFINE OPF SIZING RESULTS\n');
disp(fineTable);

%% 8. IDENTIFY FEASIBLE RESULTS

feasible = opfSuccessful & ...
           voltageViolations == 0 & ...
           qViolations == 0;

valid = find(feasible);

if isempty(valid)
    error('No feasible fine-sizing results.');
end

%% 9. FIND MINIMUM ACTIVE LOSS

[~,idxP] = min(activeLosses(valid));

bestPIndex = valid(idxP);

%% 10. FIND MINIMUM REACTIVE LOSS

[~,idxQ] = min(reactiveLosses(valid));

bestQIndex = valid(idxQ);

fprintf('\n============================================\n');
fprintf('        FINE OPF OPTIMIZATION RESULTS\n');
fprintf('============================================\n');

fprintf('\nMinimum active loss:\n');
fprintf('Rating: %.2f MVAr\n',capacitorRatings(bestPIndex));
fprintf('Loss: %.6f MW\n',activeLosses(bestPIndex));

fprintf('\nMinimum reactive loss:\n');
fprintf('Rating: %.2f MVAr\n',capacitorRatings(bestQIndex));
fprintf('Loss: %.6f MVAr\n',reactiveLosses(bestQIndex));

%% 11. PLOT ACTIVE LOSS

figure('Name','Fine OPF Active Loss');

plot(capacitorRatings,activeLosses,'-o', ...
    'LineWidth',1.5,'MarkerSize',4);

xlabel('Capacitor Rating (MVAr)');
ylabel('Active Power Loss (MW)');

title('Fine OPF Active Power Loss Sizing');

grid on;

%% 12. PLOT REACTIVE LOSS

figure('Name','Fine OPF Reactive Loss');

plot(capacitorRatings,reactiveLosses,'-o', ...
    'LineWidth',1.5,'MarkerSize',4);

xlabel('Capacitor Rating (MVAr)');
ylabel('Reactive Power Loss (MVAr)');

title('Fine OPF Reactive Power Loss Sizing');

grid on;

%% 13. PLOT BUS 14 VOLTAGE

figure('Name','Fine OPF Bus 14 Voltage');

plot(capacitorRatings,bus14Voltage,'-o', ...
    'LineWidth',1.5,'MarkerSize',4);

xlabel('Capacitor Rating (MVAr)');
ylabel('Bus 14 Voltage (p.u.)');

title('Fine OPF Bus 14 Voltage Sizing');

grid on;

%% 14. SAVE RESULTS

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

writetable(fineTable, ...
    fullfile(dataFolder,'OPF_Fine_Capacitor_Sizing.xlsx'));

saveas(figure(1), ...
    fullfile(graphsFolder,'OPF_Fine_Active_Loss.png'));

saveas(figure(2), ...
    fullfile(graphsFolder,'OPF_Fine_Reactive_Loss.png'));

saveas(figure(3), ...
    fullfile(graphsFolder,'OPF_Fine_Bus14_Voltage.png'));

fprintf('\nFINE OPF CAPACITOR SIZING COMPLETED.\n');
