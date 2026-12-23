
%% =========================================================
% PROJECT : REACTIVE POWER MANAGEMENT IN POWER SYSTEM
% SYSTEM  : IEEE 14-BUS TEST SYSTEM
% FILE    : Bus_Voltage_Profile_Comparison.m
%
% PURPOSE:
% Compare voltage profiles of all 14 buses under:
% 80%, 100%, and 120% loading
%
% Cases:
% Without capacitor
% With 7.4 MVAr capacitor at Bus 14
%% =========================================================

clc;
clear;
close all;

define_constants;

fprintf('\n');
fprintf('====================================================\n');
fprintf('       BUS VOLTAGE PROFILE COMPARISON\n');
fprintf('====================================================\n');

%% PHASE 1: PROJECT FOLDERS

scriptFolder  = fileparts(mfilename('fullpath'));
projectFolder = fileparts(scriptFolder);

resultsFolder = fullfile(projectFolder, '05_Results');
graphsFolder  = fullfile(resultsFolder, 'Graphs');
dataFolder    = fullfile(resultsFolder, 'Data');

if ~exist(graphsFolder, 'dir')
    mkdir(graphsFolder);
end

if ~exist(dataFolder, 'dir')
    mkdir(dataFolder);
end

%% PHASE 2: LOAD PREVIOUS OPF RESULTS

matFile = fullfile(dataFolder, ...
    'Loading_Condition_Analysis.mat');

if ~exist(matFile, 'file')
    error(['Loading_Condition_Analysis.mat not found. ', ...
           'Run Loading_Condition_Analysis.m first.']);
end

loadedData = load(matFile);

if ~isfield(loadedData, 'opfResults')
    error('The MAT file does not contain opfResults.');
end

opfResults = loadedData.opfResults;

loadingLevels = loadedData.loadingLevels;

fprintf('\nPreviously saved OPF results loaded successfully.\n');

%% PHASE 3: EXTRACT VOLTAGE PROFILES

numberOfLoadingLevels = length(loadingLevels);

% Store voltage profiles
voltageWithoutCap = NaN(14, numberOfLoadingLevels);
voltageWithCap    = NaN(14, numberOfLoadingLevels);

busNumbers = [];

for i = 1:numberOfLoadingLevels

    % Without capacitor
    resultWithout = opfResults{i,1};

    % With capacitor
    resultWith = opfResults{i,2};

    if isempty(resultWithout) || ~resultWithout.success
        error('Uncompensated OPF result missing for loading %.0f%%.', ...
            loadingLevels(i)*100);
    end

    if isempty(resultWith) || ~resultWith.success
        error('Compensated OPF result missing for loading %.0f%%.', ...
            loadingLevels(i)*100);
    end

    % Bus numbers and voltage magnitudes
    busNumbers = resultWithout.bus(:, BUS_I);

    voltageWithoutCap(:,i) = resultWithout.bus(:, VM);

    % Match bus numbers in the compensated results
    [found, locations] = ismember( ...
        busNumbers, resultWith.bus(:, BUS_I));

    if ~all(found)
        error('Bus numbers do not match between OPF results.');
    end

    voltageWithCap(:,i) = resultWith.bus(locations, VM);

end

fprintf('Voltage profiles extracted for all 14 buses.\n');

%% PHASE 4: CREATE COMPARISON TABLE

% Create one table for each loading level
allVoltageTables = table();

for i = 1:numberOfLoadingLevels

    loadingPercent = repmat(loadingLevels(i)*100, 14, 1);

    voltageDifference = ...
        voltageWithCap(:,i) - voltageWithoutCap(:,i);

    tempTable = table( ...
        loadingPercent, ...
        busNumbers, ...
        voltageWithoutCap(:,i), ...
        voltageWithCap(:,i), ...
        voltageDifference, ...
        'VariableNames', { ...
        'Loading_Percent', ...
        'Bus_Number', ...
        'Voltage_Without_Capacitor_pu', ...
        'Voltage_With_Capacitor_pu', ...
        'Voltage_Change_pu'});

    allVoltageTables = [allVoltageTables; tempTable];

end

fprintf('\nBUS VOLTAGE COMPARISON TABLE:\n');
disp(allVoltageTables);

%% PHASE 5: PLOT VOLTAGE PROFILES

for i = 1:numberOfLoadingLevels

    figure('Name', sprintf('Voltage Profile - %.0f%% Loading', ...
        loadingLevels(i)*100));

    plot(busNumbers, voltageWithoutCap(:,i), ...
        '-o', 'LineWidth', 1.5, 'MarkerSize', 7);

    hold on;

    plot(busNumbers, voltageWithCap(:,i), ...
        '-s', 'LineWidth', 1.5, 'MarkerSize', 7);

    % Reference voltage limits
    yline(0.94, '--r', 'Lower Limit');
    yline(1.06, '--r', 'Upper Limit');

    xlabel('Bus Number');
    ylabel('Voltage Magnitude (p.u.)');

    title(sprintf( ...
        'IEEE 14-Bus Voltage Profile - %.0f%% Loading', ...
        loadingLevels(i)*100));

    legend('Without Capacitor', ...
           'With 7.4 MVAr Capacitor', ...
           'Voltage Limits', ...
           'Location', 'best');

    xticks(busNumbers);
    xlim([min(busNumbers)-0.5, max(busNumbers)+0.5]);

    grid on;
    hold off;

    % Save each graph
    graphName = sprintf( ...
        'Voltage_Profile_%d_Percent_Loading.png', ...
        round(loadingLevels(i)*100));

    exportgraphics(gcf, ...
        fullfile(graphsFolder, graphName), ...
        'Resolution', 300);

end

%% PHASE 6: PLOT VOLTAGE IMPROVEMENT

figure('Name', 'Voltage Improvement at All Buses');

plot(busNumbers, voltageWithCap(:,1) - voltageWithoutCap(:,1), ...
    '-o', 'LineWidth', 1.5, 'MarkerSize', 7);

hold on;

plot(busNumbers, voltageWithCap(:,2) - voltageWithoutCap(:,2), ...
    '-s', 'LineWidth', 1.5, 'MarkerSize', 7);

plot(busNumbers, voltageWithCap(:,3) - voltageWithoutCap(:,3), ...
    '-^', 'LineWidth', 1.5, 'MarkerSize', 7);

yline(0, '--k');

xlabel('Bus Number');
ylabel('Voltage Change (p.u.)');

title('Voltage Improvement Due to Capacitor Compensation');

legend('80% Loading', ...
       '100% Loading', ...
       '120% Loading', ...
       'Zero Change', ...
       'Location', 'best');

xticks(busNumbers);
grid on;
hold off;

exportgraphics(gcf, ...
    fullfile(graphsFolder, ...
    'Voltage_Improvement_All_Buses.png'), ...
    'Resolution', 300);

%% PHASE 7: SAVE EXCEL RESULTS

excelFile = fullfile(dataFolder, ...
    'Bus_Voltage_Profile_Comparison.xlsx');

writetable(allVoltageTables, excelFile);

%% PHASE 8: SAVE MATLAB DATA

save(fullfile(dataFolder, ...
    'Bus_Voltage_Profile_Comparison.mat'), ...
    'busNumbers', ...
    'loadingLevels', ...
    'voltageWithoutCap', ...
    'voltageWithCap', ...
    'allVoltageTables');

%% PHASE 9: FINAL MESSAGE

fprintf('\n====================================================\n');
fprintf('       VOLTAGE PROFILE ANALYSIS COMPLETED\n');
fprintf('====================================================\n');

fprintf('\nGraphs saved in:\n%s\n', graphsFolder);

fprintf('\nExcel results saved:\n%s\n', excelFile);

fprintf('\nGenerated graphs:\n');
fprintf('1. Voltage_Profile_80_Percent_Loading.png\n');
fprintf('2. Voltage_Profile_100_Percent_Loading.png\n');
fprintf('3. Voltage_Profile_120_Percent_Loading.png\n');
fprintf('4. Voltage_Improvement_All_Buses.png\n');

fprintf('\n====================================================\n');
