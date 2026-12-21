
%% =========================================================
% IEEE 14-BUS REACTIVE POWER MANAGEMENT
% OPF-BASED CAPACITOR SIZING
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

%% 3. CAPACITOR SETTINGS

capacitorBus = 14;

busIndex = find(mpc.bus(:,BUS_I) == capacitorBus);

if isempty(busIndex)
    error('Bus 14 not found.');
end

capacitorRatings = 0:0.5:10;

n = length(capacitorRatings);

%% 4. INITIALIZE RESULT ARRAYS

activeLosses = NaN(n,1);
reactiveLosses = NaN(n,1);

bus14Voltage = NaN(n,1);
minimumVoltage = NaN(n,1);
maximumVoltage = NaN(n,1);

voltageViolations = NaN(n,1);
qViolations = NaN(n,1);

opfSuccessful = false(n,1);

%% 5. OPF SETTINGS

mpopt = mpoption( ...
    'verbose',0, ...
    'out.all',0);

%% 6. RUN OPF FOR EACH CAPACITOR RATING

fprintf('\n============================================\n');
fprintf('       OPF CAPACITOR SIZING STUDY\n');
fprintf('============================================\n');

for k = 1:n

    testCase = mpc;

    qCap = capacitorRatings(k);

    % Capacitor represented by positive bus shunt BS.
    % Its actual injection varies with voltage squared.

    testCase.bus(busIndex,BS) = ...
        testCase.bus(busIndex,BS) + qCap;

    results = runopf(testCase,mpopt);

    if results.success

        opfSuccessful(k) = true;

        % Calculate transmission losses

        activeLosses(k) = ...
            sum(results.branch(:,PF) + results.branch(:,PT));

        reactiveLosses(k) = ...
            sum(results.branch(:,QF) + results.branch(:,QT));

        % Voltage results

        bus14Voltage(k) = results.bus(busIndex,VM);

        minimumVoltage(k) = min(results.bus(:,VM));

        maximumVoltage(k) = max(results.bus(:,VM));

        % Voltage limit check

        vViolation = ...
            (results.bus(:,VM) < results.bus(:,VMIN)-1e-6) | ...
            (results.bus(:,VM) > results.bus(:,VMAX)+1e-6);

        voltageViolations(k) = sum(vViolation);

        % Generator reactive power limit check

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

sizingTable = table( ...
    capacitorRatings', ...
    activeLosses, ...
    reactiveLosses, ...
    bus14Voltage, ...
    minimumVoltage, ...
    maximumVoltage, ...
    voltageViolations, ...
    qViolations, ...
    opfSuccessful, ...
    'VariableNames', ...
    {'Capacitor_MVAr','Active_Loss_MW', ...
     'Reactive_Loss_MVAr','Bus14_Voltage_pu', ...
     'Minimum_Voltage_pu','Maximum_Voltage_pu', ...
     'Voltage_Violations','Q_Limit_Violations', ...
     'OPF_Success'});

fprintf('\nOPF CAPACITOR SIZING RESULTS\n');
disp(sizingTable);

%% 8. IDENTIFY FEASIBLE SOLUTIONS

feasible = opfSuccessful & ...
           voltageViolations == 0 & ...
           qViolations == 0;

validIndices = find(feasible);

if isempty(validIndices)
    error('No feasible OPF capacitor sizing result found.');
end

%% 9. FIND MINIMUM ACTIVE LOSS

[~,idxP] = min(activeLosses(validIndices));

bestPIndex = validIndices(idxP);

%% 10. FIND MINIMUM REACTIVE LOSS

[~,idxQ] = min(reactiveLosses(validIndices));

bestQIndex = validIndices(idxQ);

fprintf('\n============================================\n');
fprintf('             OPTIMIZATION RESULTS\n');
fprintf('============================================\n');

fprintf('\nMinimum active loss:\n');
fprintf('Capacitor rating: %.2f MVAr\n', ...
    capacitorRatings(bestPIndex));

fprintf('Active loss: %.6f MW\n', ...
    activeLosses(bestPIndex));

fprintf('\nMinimum reactive loss:\n');
fprintf('Capacitor rating: %.2f MVAr\n', ...
    capacitorRatings(bestQIndex));

fprintf('Reactive loss: %.6f MVAr\n', ...
    reactiveLosses(bestQIndex));

%% 11. PLOT ACTIVE POWER LOSS

figure('Name','OPF Active Loss Sizing');

plot(capacitorRatings,activeLosses,'-o', ...
    'LineWidth',1.5,'MarkerSize',5);

xlabel('Capacitor Rating (MVAr)');
ylabel('Active Power Loss (MW)');

title('OPF Active Power Loss vs Capacitor Rating');

grid on;

%% 12. PLOT REACTIVE POWER LOSS

figure('Name','OPF Reactive Loss Sizing');

plot(capacitorRatings,reactiveLosses,'-o', ...
    'LineWidth',1.5,'MarkerSize',5);

xlabel('Capacitor Rating (MVAr)');
ylabel('Reactive Power Loss (MVAr)');

title('OPF Reactive Power Loss vs Capacitor Rating');

grid on;

%% 13. PLOT BUS 14 VOLTAGE

figure('Name','OPF Bus 14 Voltage Sizing');

plot(capacitorRatings,bus14Voltage,'-o', ...
    'LineWidth',1.5,'MarkerSize',5);

xlabel('Capacitor Rating (MVAr)');
ylabel('Bus 14 Voltage (p.u.)');

title('OPF Bus 14 Voltage vs Capacitor Rating');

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

writetable(sizingTable, ...
    fullfile(dataFolder,'OPF_Capacitor_Sizing.xlsx'));

saveas(figure(1), ...
    fullfile(graphsFolder,'OPF_Active_Loss_Sizing.png'));

saveas(figure(2), ...
    fullfile(graphsFolder,'OPF_Reactive_Loss_Sizing.png'));

saveas(figure(3), ...
    fullfile(graphsFolder,'OPF_Bus14_Voltage_Sizing.png'));

save(fullfile(dataFolder,'OPF_Capacitor_Sizing.mat'), ...
    'sizingTable','capacitorRatings','bestPIndex','bestQIndex');

fprintf('\nOPF CAPACITOR SIZING COMPLETED.\n');
