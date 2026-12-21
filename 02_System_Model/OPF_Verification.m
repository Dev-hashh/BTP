
%% =========================================================
% IEEE 14-BUS SYSTEM
% OPTIMAL POWER FLOW FEASIBILITY CHECK
% MATLAB + MATPOWER 8.1
%% =========================================================

clc;
clear;
close all;

define_constants;

%% 1. Load standard IEEE 14-bus case

mpc = loadcase('case14');

%% 2. Apply proposed generator voltage settings

targetBuses = [6 8];

for k = 1:length(targetBuses)

    idx = find(mpc.gen(:,GEN_BUS) == targetBuses(k) & ...
               mpc.gen(:,GEN_STATUS) > 0);

    if ~isempty(idx)
        mpc.gen(idx,VG) = 1.05;
    end

end

%% 3. Configure OPF

mpopt = mpoption( ...
    'verbose', 1, ...
    'out.all', 0);

%% 4. Run optimal power flow

fprintf('\n============================================\n');
fprintf('       IEEE 14-BUS OPF VERIFICATION\n');
fprintf('============================================\n');

results = runopf(mpc,mpopt);

if ~results.success
    error('Optimal power flow did not converge.');
end

fprintf('\nOPF CONVERGED SUCCESSFULLY.\n');

%% 5. Check bus voltages

busNumbers = results.bus(:,BUS_I);
voltages = results.bus(:,VM);

voltageViolation = ...
    (voltages < results.bus(:,VMIN)-1e-6) | ...
    (voltages > results.bus(:,VMAX)+1e-6);

voltageTable = table( ...
    busNumbers, ...
    voltages, ...
    results.bus(:,VMIN), ...
    results.bus(:,VMAX), ...
    voltageViolation, ...
    'VariableNames', ...
    {'Bus','Voltage_pu','Vmin_pu','Vmax_pu','Violation'});

fprintf('\nBUS VOLTAGE RESULTS\n');
disp(voltageTable);

%% 6. Check generator reactive power

genTable = table( ...
    results.gen(:,GEN_BUS), ...
    results.gen(:,PG), ...
    results.gen(:,QG), ...
    results.gen(:,QMIN), ...
    results.gen(:,QMAX), ...
    'VariableNames', ...
    {'Bus','P_MW','Q_MVAr','Qmin','Qmax'});

fprintf('\nGENERATOR RESULTS\n');
disp(genTable);

%% 7. Calculate system losses

activeLoss = sum(results.branch(:,PF) + ...
                 results.branch(:,PT));

reactiveLoss = sum(results.branch(:,QF) + ...
                   results.branch(:,QT));

fprintf('\nOPF RESULTS\n');
fprintf('Active power losses: %.6f MW\n',activeLoss);
fprintf('Reactive power losses: %.6f MVAr\n',reactiveLoss);

if any(voltageViolation)
    fprintf('\nVoltage violations remain.\n');
else
    fprintf('\nAll bus voltage limits satisfied.\n');
end

%% 8. Plot voltage profile

figure;

bar(busNumbers,voltages);

xlabel('Bus Number');
ylabel('Voltage Magnitude (p.u.)');

title('IEEE 14-Bus OPF Voltage Profile');

grid on;
xticks(busNumbers);

fprintf('\nOPF VERIFICATION COMPLETED.\n');
