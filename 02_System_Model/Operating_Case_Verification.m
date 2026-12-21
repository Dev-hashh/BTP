
%% =========================================================
% IEEE 14-BUS REACTIVE POWER MANAGEMENT
% OPERATING CASE VERIFICATION
% MATLAB + MATPOWER 8.1
%% =========================================================

clc;
clear;
close all;

define_constants;

%% 1. LOAD ORIGINAL IEEE 14-BUS CASE

mpc = loadcase('case14');

fprintf('\n============================================\n');
fprintf('      OPERATING CASE VERIFICATION\n');
fprintf('============================================\n');

%% 2. MODIFY GENERATOR VOLTAGE SETPOINTS
% Keep the original case data unchanged.
% Use a separate working copy.

% Set generator voltage targets at Bus 6 and Bus 8 to 1.05 pu.

targetBuses = [6 8];
targetVoltages = [1.05 1.05];

for k = 1:length(targetBuses)

    genIndex = find(mpc.gen(:,GEN_BUS) == targetBuses(k) & ...
                    mpc.gen(:,GEN_STATUS) > 0);

    if isempty(genIndex)
        error('No online generator found at Bus %d.', ...
              targetBuses(k));
    end

    mpc.gen(genIndex,VG) = targetVoltages(k);

end

fprintf('\nGenerator voltage setpoints updated:\n');

for k = 1:length(targetBuses)
    fprintf('Bus %d: %.4f pu\n', ...
        targetBuses(k),targetVoltages(k));
end

%% 3. DISPLAY ORIGINAL VOLTAGE LIMITS

fprintf('\nBUS VOLTAGE LIMITS\n');

limitTable = table( ...
    mpc.bus(:,BUS_I), ...
    mpc.bus(:,VMIN), ...
    mpc.bus(:,VMAX), ...
    'VariableNames',{'Bus','Minimum_Voltage','Maximum_Voltage'});

disp(limitTable);

%% 4. RUN POWER FLOW WITH GENERATOR Q-LIMIT ENFORCEMENT

mpopt = mpoption( ...
    'verbose',1, ...
    'out.all',0, ...
    'pf.enforce_q_lims',1);

fprintf('\nRunning uncompensated power flow...\n');

results = runpf(mpc,mpopt);

if ~results.success
    error('Operating case power flow did not converge.');
end

fprintf('\nPower flow converged successfully.\n');

%% 5. CHECK BUS VOLTAGE LIMITS

voltage = results.bus(:,VM);
busNumbers = results.bus(:,BUS_I);

voltageLow = results.bus(:,VMIN);
voltageHigh = results.bus(:,VMAX);

voltageViolation = ...
    (voltage < voltageLow-1e-6) | ...
    (voltage > voltageHigh+1e-6);

voltageTable = table( ...
    busNumbers,voltage,voltageLow,voltageHigh, ...
    voltageViolation, ...
    'VariableNames', ...
    {'Bus','Voltage_pu','Vmin_pu','Vmax_pu','Violation'});

fprintf('\nBUS VOLTAGE VERIFICATION\n');
disp(voltageTable);

if any(voltageViolation)
    fprintf('\nVoltage limit violations remain at:\n');
    disp(busNumbers(voltageViolation)');
else
    fprintf('\nAll bus voltages are within their limits.\n');
end

%% 6. CHECK GENERATOR REACTIVE POWER LIMITS

onlineGen = results.gen(:,GEN_STATUS) > 0;

qViolation = onlineGen & ...
    ((results.gen(:,QG) < results.gen(:,QMIN)-1e-6) | ...
     (results.gen(:,QG) > results.gen(:,QMAX)+1e-6));

generatorTable = table( ...
    results.gen(:,GEN_BUS), ...
    results.gen(:,QG), ...
    results.gen(:,QMIN), ...
    results.gen(:,QMAX), ...
    results.gen(:,GEN_STATUS), ...
    qViolation, ...
    'VariableNames', ...
    {'Bus','Q_Generation_MVAr','Qmin','Qmax', ...
     'Status','Violation'});

fprintf('\nGENERATOR Q-LIMIT VERIFICATION\n');
disp(generatorTable);

if any(qViolation)
    fprintf('\nGenerator Q-limit violations detected.\n');
else
    fprintf('\nAll online generator Q outputs satisfy their limits.\n');
end

%% 7. CALCULATE SYSTEM LOSSES

activeLoss = sum(results.branch(:,PF) + ...
                 results.branch(:,PT));

reactiveLoss = sum(results.branch(:,QF) + ...
                   results.branch(:,QT));

fprintf('\nOPERATING CASE RESULTS\n');
fprintf('Active power losses   : %.6f MW\n',activeLoss);
fprintf('Reactive power losses : %.6f MVAr\n',reactiveLoss);

fprintf('Minimum bus voltage   : %.6f pu\n',min(voltage));
fprintf('Maximum bus voltage   : %.6f pu\n',max(voltage));

%% 8. SAVE VERIFIED OPERATING CASE

projectFolder = fileparts(fileparts(mfilename('fullpath')));

dataFolder = fullfile(projectFolder,'05_Results','Data');

if ~exist(dataFolder,'dir')
    mkdir(dataFolder);
end

save(fullfile(dataFolder,'IEEE14_Operating_Case.mat'), ...
    'mpc','results','voltageTable','generatorTable');

writetable(voltageTable, ...
    fullfile(dataFolder,'Operating_Case_Voltage_Check.xlsx'));

writetable(generatorTable, ...
    fullfile(dataFolder,'Operating_Case_Generator_Check.xlsx'));

fprintf('\nOPERATING CASE VERIFICATION COMPLETED.\n');
