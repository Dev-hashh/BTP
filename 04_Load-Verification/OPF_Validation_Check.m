
%% OPF VALIDATION CHECK - IEEE 14 BUS

clc;
clear;
define_constants;

mpc = loadcase('case14');

% Apply the same initial voltage setpoints
targetBuses = [6 8];

for k = 1:length(targetBuses)
    idx = find(mpc.gen(:, GEN_BUS) == targetBuses(k) & ...
        mpc.gen(:, GEN_STATUS) > 0);
    mpc.gen(idx, VG) = 1.05;
end

% Apply the same 7.4 MVAr capacitor at Bus 14
idx14 = find(mpc.bus(:, BUS_I) == 14);
mpc.bus(idx14, BS) = mpc.bus(idx14, BS) + 7.4;

% Run OPF at 100% loading
mpopt = mpoption('verbose', 0, 'out.all', 0);
results = runopf(mpc, mpopt);

if ~results.success
    error('Validation OPF failed.');
end

fprintf('\n===== GENERATOR VOLTAGE AND Q VALIDATION =====\n');

genBus = results.gen(:, GEN_BUS);
genVoltage = results.gen(:, VG);
genQ = results.gen(:, QG);
genQmin = results.gen(:, QMIN);
genQmax = results.gen(:, QMAX);

generatorTable = table( ...
    genBus, genVoltage, genQ, genQmin, genQmax, ...
    'VariableNames', ...
    {'Bus','Voltage_pu','QG_MVAr','Qmin_MVAr','Qmax_MVAr'});

disp(generatorTable);

fprintf('\n===== BUS VOLTAGE LIMITS =====\n');

bus = results.bus;

busTable = table( ...
    bus(:, BUS_I), ...
    bus(:, VM), ...
    bus(:, VMIN), ...
    bus(:, VMAX), ...
    'VariableNames', ...
    {'Bus','Voltage_pu','Vmin_pu','Vmax_pu'});

disp(busTable);

fprintf('\n===== GENERATOR COST DATA =====\n');
disp(mpc.gencost);

fprintf('\n===== OPF VALIDATION COMPLETED =====\n');
