
%% FINE CAPACITOR SIZING AT BUS 14
% IEEE 14-BUS SYSTEM - MATPOWER

clc;
clear;
close all;

define_constants;

%% 1. Load system

mpc = loadcase('case14');

mpopt = mpoption('verbose',0,'out.all',0);

targetBus = 14;

busIndex = find(mpc.bus(:,BUS_I)==targetBus);

%% 2. Fine capacitor ratings

capacitorRatings = 6:0.1:8;

n = length(capacitorRatings);

activeLosses = NaN(n,1);
reactiveLosses = NaN(n,1);
bus14Voltage = NaN(n,1);
minimumVoltage = NaN(n,1);
maximumVoltage = NaN(n,1);

%% 3. Run simulations

for k = 1:n

    testCase = mpc;

    qCap = capacitorRatings(k);

    testCase.bus(busIndex,BS) = ...
        testCase.bus(busIndex,BS) + qCap;

    results = runpf(testCase,mpopt);

    if results.success

        activeLosses(k) = ...
            sum(results.branch(:,PF)+results.branch(:,PT));

        reactiveLosses(k) = ...
            sum(results.branch(:,QF)+results.branch(:,QT));

        bus14Voltage(k) = results.bus(busIndex,VM);

        minimumVoltage(k) = min(results.bus(:,VM));

        maximumVoltage(k) = max(results.bus(:,VM));

    end

end

%% 4. Results table

fineTable = table( ...
    capacitorRatings', ...
    activeLosses, ...
    reactiveLosses, ...
    bus14Voltage, ...
    minimumVoltage, ...
    maximumVoltage, ...
    'VariableNames', ...
    {'Capacitor_MVAr','Active_Loss_MW', ...
    'Reactive_Loss_MVAr','Bus14_Voltage_pu', ...
    'Minimum_Voltage_pu','Maximum_Voltage_pu'});

disp(fineTable);

%% 5. Find minimum active and reactive losses

valid = find(isfinite(activeLosses));

[~,idxP] = min(activeLosses(valid));
bestPIndex = valid(idxP);

[~,idxQ] = min(reactiveLosses(valid));
bestQIndex = valid(idxQ);

fprintf('\nFINE SIZING RESULTS\n');

fprintf('Minimum active loss rating: %.2f MVAr\n', ...
    capacitorRatings(bestPIndex));

fprintf('Minimum active loss: %.6f MW\n', ...
    activeLosses(bestPIndex));

fprintf('Minimum reactive loss rating: %.2f MVAr\n', ...
    capacitorRatings(bestQIndex));

fprintf('Minimum reactive loss: %.6f MVAr\n', ...
    reactiveLosses(bestQIndex));

%% 6. Plot active losses

figure;

plot(capacitorRatings,activeLosses,'-o', ...
    'LineWidth',1.5,'MarkerSize',4);

xlabel('Capacitor Rating (MVAr)');
ylabel('Active Power Loss (MW)');

title('Fine Capacitor Sizing - Active Power Loss');

grid on;

%% 7. Plot reactive losses

figure;

plot(capacitorRatings,reactiveLosses,'-o', ...
    'LineWidth',1.5,'MarkerSize',4);

xlabel('Capacitor Rating (MVAr)');
ylabel('Reactive Power Loss (MVAr)');

title('Fine Capacitor Sizing - Reactive Power Loss');

grid on;

%% 8. Plot Bus 14 voltage

figure;

plot(capacitorRatings,bus14Voltage,'-o', ...
    'LineWidth',1.5,'MarkerSize',4);

xlabel('Capacitor Rating (MVAr)');
ylabel('Bus 14 Voltage (p.u.)');

title('Fine Capacitor Sizing - Bus 14 Voltage');

grid on;

%% 9. Save results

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
    fullfile(dataFolder,'Fine_Capacitor_Sizing.xlsx'));

saveas(figure(1), ...
    fullfile(graphsFolder,'Fine_Active_Loss.png'));

saveas(figure(2), ...
    fullfile(graphsFolder,'Fine_Reactive_Loss.png'));

saveas(figure(3), ...
    fullfile(graphsFolder,'Fine_Bus14_Voltage.png'));

fprintf('\nFine capacitor sizing completed.\n');
