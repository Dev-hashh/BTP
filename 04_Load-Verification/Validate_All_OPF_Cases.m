
%% VALIDATE ALL SIX LOADING STUDY OPF CASES

clc;
clear;
define_constants;

scriptFolder = fileparts(mfilename('fullpath'));
projectFolder = fileparts(scriptFolder);

matFile = fullfile(projectFolder, '05_Results', ...
    'Data', 'Loading_Condition_Analysis.mat');

if ~isfile(matFile)
    error('Loading_Condition_Analysis.mat not found.');
end

S = load(matFile);

opfResults = S.opfResults;
loadingLevels = S.loadingLevels;

nLoading = length(loadingLevels);
rows = nLoading * 2;

Loading = zeros(rows,1);
Compensation = strings(rows,1);
OPF_Success = false(rows,1);
MinVoltage = NaN(rows,1);
MaxVoltage = NaN(rows,1);
VoltageViolations = NaN(rows,1);
GeneratorQViolations = NaN(rows,1);
MaxQViolation = NaN(rows,1);

row = 0;

for i = 1:nLoading
    for j = 1:2

        row = row + 1;

        r = opfResults{i,j};

        Loading(row) = loadingLevels(i)*100;

        if j == 1
            Compensation(row) = "Without Capacitor";
        else
            Compensation(row) = "With Capacitor";
        end

        if isempty(r) || ~r.success
            continue;
        end

        OPF_Success(row) = true;

        V = r.bus(:,VM);
        Vmin = r.bus(:,VMIN);
        Vmax = r.bus(:,VMAX);

        MinVoltage(row) = min(V);
        MaxVoltage(row) = max(V);

        VoltageViolations(row) = sum( ...
            V < Vmin-1e-6 | V > Vmax+1e-6);

        online = r.gen(:,GEN_STATUS) > 0;

        qDiff = max([ ...
            r.gen(:,QMIN)-r.gen(:,QG), ...
            r.gen(:,QG)-r.gen(:,QMAX), ...
            zeros(size(r.gen,1),1)], [], 2);

        qDiff(~online) = 0;

        GeneratorQViolations(row) = sum(qDiff > 1e-6);
        MaxQViolation(row) = max(qDiff);

    end
end

ValidationTable = table( ...
    Loading, Compensation, OPF_Success, ...
    MinVoltage, MaxVoltage, ...
    VoltageViolations, GeneratorQViolations, ...
    MaxQViolation);

disp(ValidationTable);

outFile = fullfile(projectFolder, '05_Results', ...
    'Data', 'OPF_Validation_All_Cases.xlsx');

writetable(ValidationTable, outFile);

fprintf('\nValidation table saved to:\n%s\n',outFile);
