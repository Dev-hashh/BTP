# MATLAB and MATPOWER Simulation Guide

## 1. Software environment

The project environment reported during setup: - MATLAB R2026b. -
MATPOWER 8.1. - Windows 11.

Record the exact installation paths and versions in the final report.
MATPOWER must be on the MATLAB path for functions such as `loadcase`,
`runpf`, `runopf`, `mpoption` and `define_constants` to work.

## 2. Keep the project independent

Do not continue saving project files inside:
`.../MATLAB/Examples/R2026b/sims cape electrical/IEEE9BusLoadflowExample`

The MathWorks IEEE 9-bus example is not the IEEE 14-bus project. Create
a separate project folder such as:
`Documents/MATLAB/IEEE14_Reactive_Power_Project`

Use the dedicated folder as MATLAB's Current Folder. Keep original
MathWorks example files untouched.

## 3. Basic environment checks

Run these commands in the MATLAB Command Window:

``` matlab
version
which loadcase -all
which runpf -all
which runopf -all
which define_constants -all
```

The returned paths should point to the intended MATPOWER installation.
If multiple MATPOWER versions appear, remove unintended duplicate paths
and retain the version being used for the project.

## 4. Load and inspect the IEEE 14-bus case

``` matlab
define_constants;
mpc = loadcase('case14');

fprintf('Base MVA: %.2f\n', mpc.baseMVA);
fprintf('Number of buses: %d\n', size(mpc.bus,1));
fprintf('Number of generators: %d\n', size(mpc.gen,1));
fprintf('Number of branches: %d\n', size(mpc.branch,1));

disp(mpc.bus(:, [BUS_I, BUS_TYPE, PD, QD, VM, VA, VMIN, VMAX]));
disp(mpc.gen(:, [GEN_BUS, PG, QG, QMAX, QMIN, VG, GEN_STATUS]));
disp(mpc.branch(:, [F_BUS, T_BUS, BR_R, BR_X, BR_B, RATE_A, TAP, SHIFT, BR_STATUS]));
```

Save a copy of the original case before making modifications:

``` matlab
mpcOriginal = mpc;
```

## 5. Run an AC power flow

``` matlab
mpopt = mpoption('verbose', 1, 'out.all', 1);
resultsPF = runpf(mpc, mpopt);

if resultsPF.success
    disp('AC power flow converged.');
else
    warning('AC power flow did not converge.');
end
```

A successful solver status does not by itself prove that all operating
limits are satisfied. Check voltage and generator reactive-power limits
separately.

## 6. Calculate branch-end power sums

``` matlab
define_constants;

activeLossMW = sum(resultsPF.branch(:, PF) + resultsPF.branch(:, PT));
reactiveBranchEndSumMVAr = sum(resultsPF.branch(:, QF) + resultsPF.branch(:, QT));

fprintf('Active branch loss sum: %.6f MW\n', activeLossMW);
fprintf('Reactive branch-end sum: %.6f MVAr\n', reactiveBranchEndSumMVAr);
```

Use the same calculation for every compared case. Label the reactive
quantity accurately in the report.

## 7. Generator voltage setpoint modification

The current study changed online generator voltage setpoints at Buses 6
and 8 to 1.05 p.u.:

``` matlab
targetBuses = [6 8];

for k = 1:numel(targetBuses)
    idx = find(mpc.gen(:, GEN_BUS) == targetBuses(k) & ...
               mpc.gen(:, GEN_STATUS) > 0);
    if isempty(idx)
        error('No online generator found at Bus %d.', targetBuses(k));
    end
    mpc.gen(idx, VG) = 1.05;
end
```

This is a study assumption, not a universal setting. Preserve the
original case and document the modification. Check the resulting voltage
and Q-limit behaviour.

## 8. Capacitor representation

MATPOWER uses the bus matrix `BS` field for shunt susceptance. Positive
`BS` corresponds to capacitive injection under the MATPOWER convention.
The numerical value is in MVAr at 1.0 p.u. on the system base
convention, and actual injection varies with voltage squared.

Do not assume that adding the nominal MVAr value directly to `BS` is
correct for every base-MVA convention. Confirm the conversion used in
the script. If the nominal capacitor rating is
(Q\_{C,`\text{rated}`{=tex}}) at 1 p.u., then a common conversion is: \[
BS = Q\_{C,`\text{rated}`{=tex}}/V\_{`\text{base,pu}`{=tex}}\^2 \] under
the case's base-MVA convention, where the rated voltage reference is
normally 1 p.u. on the bus base. Verify against MATPOWER documentation
and a simple test case.

For each solution, report both the entered nominal rating and the actual
injection at the solved voltage.

## 9. Run OPF

``` matlab
mpopt = mpoption('verbose', 1, 'out.all', 1);
resultsOPF = runopf(mpc, mpopt);

if resultsOPF.success
    disp('OPF converged.');
else
    warning('OPF did not converge.');
end
```

Inspect the generator cost data before interpreting what the OPF is
optimizing:

``` matlab
disp(mpc.gencost);
```

If the project intends to minimize losses, confirm that the objective
function actually represents loss minimization. Do not infer the
objective from the fact that loss values are printed.

## 10. Constraint checks

``` matlab
define_constants;

v = resultsOPF.bus(:, VM);
vmin = resultsOPF.bus(:, VMIN);
vmax = resultsOPF.bus(:, VMAX);

voltageViolation = (v < vmin - 1e-6) | (v > vmax + 1e-6);

online = resultsOPF.gen(:, GEN_STATUS) > 0;
qg = resultsOPF.gen(:, QG);
qmin = resultsOPF.gen(:, QMIN);
qmax = resultsOPF.gen(:, QMAX);

qViolation = online & (qg < qmin - 1e-6 | qg > qmax + 1e-6);

fprintf('Voltage violations: %d\n', nnz(voltageViolation));
fprintf('Generator Q violations: %d\n', nnz(qViolation));
```

If generator reactive limits are enforced during an AC power-flow run,
the solver may change bus types. Record this behaviour.

## 11. Saving outputs

Recommended:

``` matlab
save('case14_OPF_results.mat', 'resultsOPF', 'mpc', 'mpopt');
writetable(busTable, 'case14_bus_results.xlsx');
exportgraphics(gcf, 'voltage_profile.png', 'Resolution', 300);
```

Use a separate output file for every scenario. Do not overwrite the only
copy of baseline results.

## 12. Common issues

-   **Undefined `loadcase`:** MATPOWER is not on the MATLAB path.
-   **Wrong `case14`:** Check `which case14 -all` and ensure the
    intended MATPOWER case is loaded.
-   **Unexpected results:** Check generator setpoints, load scaling,
    base MVA, shunt sign and whether PF or OPF was used.
-   **Voltage limit warnings:** Distinguish solver convergence from
    feasibility. A converged solution may still violate a limit.
-   **Different figures from earlier screenshots:** Confirm that the
    same script, case, objective, limits and capacitor conversion were
    used.
-   **Results saved in the 9-bus example folder:** Change MATLAB Current
    Folder to the dedicated IEEE 14-bus project directory and use
    explicit output paths.
