%% POWER FACTOR ANALYSIS - IEEE 14 BUS SYSTEM
% Reads existing loading-study results. No OPF rerun is required.
% Input : 05_Results/Data/Loading_Condition_Analysis.xlsx
% Outputs: Power_Factor_Analysis.xlsx and Power_Factor_Comparison.png

clear; clc; close all;

%% 1. Locate project folders and input workbook
scriptFolder = fileparts(mfilename('fullpath'));
projectRoot = scriptFolder;

% If this script is saved inside a subfolder, move to the project root
% manually by setting projectRoot below if automatic detection is unsuitable.
dataFolder = fullfile(projectRoot, '05_Results', 'Data');
graphFolder = fullfile(projectRoot, '05_Results', 'Graphs');

inputFile = fullfile(dataFolder, 'Loading_Condition_Analysis.xlsx');

if ~isfile(inputFile)
    error(['Could not find input workbook: ' inputFile newline ...
        'Save this script in the main project folder, or update projectRoot.']);
end

if ~isfolder(dataFolder)
    mkdir(dataFolder);
end
if ~isfolder(graphFolder)
    mkdir(graphFolder);
end

%% 2. Read existing loading-condition results
T = readtable(inputFile, 'VariableNamingRule', 'preserve');

requiredColumns = { ...
    'Loading_Percent', ...
    'Compensation', ...
    'Total_Load_MW', ...
    'Total_Load_MVAr', ...
    'Actual_Capacitor_Injection_MVAr'};

for k = 1:numel(requiredColumns)
    if ~ismember(requiredColumns{k}, T.Properties.VariableNames)
        error('Required column is missing from workbook: %s', requiredColumns{k});
    end
end

loadingLevels = sort(unique(T.Loading_Percent));
nLevels = numel(loadingLevels);

%% 3. Calculate power factors
Loading_Percent = zeros(nLevels,1);
Total_Load_MW = zeros(nLevels,1);
Total_Load_MVAr = zeros(nLevels,1);
Load_PF = zeros(nLevels,1);
PF_Without_Capacitor = zeros(nLevels,1);
PF_With_Capacitor = zeros(nLevels,1);
Capacitor_Injection_MVAr = zeros(nLevels,1);
PF_Improvement_Percentage = zeros(nLevels,1);

for i = 1:nLevels
    loadLevel = loadingLevels(i);
    rows = T(T.Loading_Percent == loadLevel, :);

    % Identify the two cases using the Compensation text
    compText = string(rows.Compensation);
    noCapRow = contains(compText, "Without", 'IgnoreCase', true);
    withCapRow = contains(compText, "With", 'IgnoreCase', true) & ...
                 ~contains(compText, "Without", 'IgnoreCase', true);

    if sum(noCapRow) ~= 1 || sum(withCapRow) ~= 1
        error('Expected exactly one compensated and one uncompensated row at %g%% loading.', loadLevel);
    end

    rowNoCap = rows(noCapRow,:);
    rowWithCap = rows(withCapRow,:);

    P = rowNoCap.Total_Load_MW;
    Qload = rowNoCap.Total_Load_MVAr;
    QcapActual = rowWithCap.Actual_Capacitor_Injection_MVAr;

    % Load PF: the capacitor does not change the load demand itself
    pfLoad = P / sqrt(P^2 + Qload^2);

    % Uncompensated load-boundary PF
    pfNoCap = pfLoad;

    % Approximate net reactive demand after local capacitor injection
    Qnet = Qload - QcapActual;
    pfWithCap = P / sqrt(P^2 + Qnet^2);

    Loading_Percent(i) = loadLevel;
    Total_Load_MW(i) = P;
    Total_Load_MVAr(i) = Qload;
    Load_PF(i) = pfLoad;
    PF_Without_Capacitor(i) = pfNoCap;
    PF_With_Capacitor(i) = pfWithCap;
    Capacitor_Injection_MVAr(i) = QcapActual;
    PF_Improvement_Percentage(i) = ...
        (pfWithCap - pfNoCap) / pfNoCap * 100;
end

%% 4. Create and display results table
Results = table(Loading_Percent, Total_Load_MW, Total_Load_MVAr, ...
    Capacitor_Injection_MVAr, Load_PF, PF_Without_Capacitor, ...
    PF_With_Capacitor, PF_Improvement_Percentage);

disp('POWER FACTOR ANALYSIS RESULTS');
disp(Results);

%% 5. Save results to Excel
outputExcel = fullfile(dataFolder, 'Power_Factor_Analysis.xlsx');
writetable(Results, outputExcel);

%% 6. Plot PF comparison
figure('Color','w','Name','Power Factor Comparison');
bar(Loading_Percent, ...
    [PF_Without_Capacitor, PF_With_Capacitor], 'grouped');

grid on;
xlabel('Loading Condition (%)');
ylabel('Power Factor (p.u.)');
title('Approximate Load-Boundary Power Factor with and without Capacitor');
legend('Without Capacitor', 'With 7.4 MVAr Capacitor', ...
    'Location','southoutside','Orientation','horizontal');
ylim([0 1]);
xticks(Loading_Percent);

outputGraph = fullfile(graphFolder, 'Power_Factor_Comparison.png');
exportgraphics(gcf, outputGraph, 'Resolution', 300);

%% 7. Completion message
fprintf('\nPower factor analysis completed successfully.\n');
fprintf('Excel results: %s\n', outputExcel);
fprintf('Comparison graph: %s\n', outputGraph);
fprintf(['\nNote: PF_With_Capacitor is an approximate load-plus-capacitor ' ...
    'boundary PF. It is not the exact grid/source PF.\n']);
