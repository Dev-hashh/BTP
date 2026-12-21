# Research Methodology

## 1. Study design

The project follows a simulation-based comparative methodology. The same
IEEE 14-bus network is solved under a baseline condition and under one
or more capacitor-compensation conditions. The system is then evaluated
under multiple loading levels.

The analysis is steady-state and uses the AC network equations. MATPOWER
8.1 is used from MATLAB.

## 2. Network model

The starting point is MATPOWER's standard `case14` data. The case
contains bus, generator, branch and generator-cost information. The
original case must remain unchanged.

A project-specific working copy is created in memory or saved under a
new filename. The project has used generator voltage setpoints of 1.05
p.u. at Buses 6 and 8 for the compensation and OPF investigations.
Confirm these modifications against the saved script and
supervisor-approved methodology before final reporting.

Record the following model information in the report: - MATPOWER
version. - Case file name and source. - Base MVA. - Number of buses,
generators, branches and loads. - Slack, PV and PQ bus
classifications. - Generator P/Q limits and voltage setpoints. - Bus
voltage limits. - Branch impedance, charging and transformer tap data. -
Any parameter modifications made to the standard case.

## 3. Baseline case

1.  Load `case14`.
2.  Apply only the explicitly documented project modifications.
3.  Run AC power flow using `runpf`.
4.  Confirm successful convergence.
5.  Extract voltage magnitude and angle at each bus.
6.  Calculate total active branch loss and the selected reactive
    branch-end sum.
7.  Identify minimum and maximum bus voltage.
8.  Check bus-voltage and generator reactive-power limits.
9.  Save the result structure and export a bus/branch summary.

Do not mix a baseline `runpf` result with a compensated `runopf` result
in one comparison. Comparisons must use a consistent solution method and
consistent constraints unless the purpose is explicitly to compare PF
with OPF.

## 4. Candidate capacitor-bus selection

Candidate buses should be selected based on documented criteria, for
example: - Load buses suitable for local reactive support. -
Lower-voltage buses or buses with higher reactive demand. - Exclusion of
generator or reference buses where inappropriate. - Sensitivity of
voltage and losses to a small test injection. - Practical and modelling
considerations.

The current study has proceeded with Bus 14 as the main candidate. The
final report should show how the candidate selection was made and should
not claim Bus 14 is globally optimal unless all relevant candidate buses
and comparable optimization criteria were evaluated.

## 5. Capacitor model

In MATPOWER, a shunt susceptance is represented by the `BS` column of
the bus matrix. Under MATPOWER's convention, positive `BS` represents
capacitive reactive injection at nominal voltage.

For a shunt susceptance (B), the reactive injection magnitude varies
with squared bus voltage. If the case base is (S\_{`\text{base}`{=tex}})
MVA and the bus voltage is (V) p.u., the corresponding shunt reactive
injection is proportional to: \[ Q\_{`\text{sh}`{=tex}} =
B\_{`\text{pu}`{=tex}} V\^2 S\_{`\text{base}`{=tex}}. \]

The exact mapping between the user-entered "MVAr rating" and the
MATPOWER `BS` value must be explicit. A nominal rating at 1.0 p.u. and
the actual injection at the solved voltage are not the same. The shared
MATLAB table illustrates this: a 7.4 nominal input produced an actual
injection of approximately 8.011 MVAr at the solved bus voltage in that
OPF case. Recheck the code's conversion and units before describing the
equipment rating.

## 6. Capacitor location and sizing

The study has examined Bus 14 and swept capacitor settings over a range.
The coarse sweep identified a region near 7--8 MVAr. Fine sizing then
examined smaller increments around the minimum.

A defensible sizing procedure is: 1. Define an admissible rating range
based on project scope. 2. Run a separate OPF case for every candidate
rating. 3. Record solver success. 4. Record objective value, losses, bus
voltage and actual shunt injection. 5. Count voltage-limit violations.
6. Check generator Q outputs against Qmin and Qmax. 7. Exclude failed or
infeasible cases. 8. Select the rating according to a predeclared
criterion.

The active-loss-minimizing rating and reactive-loss-minimizing rating
can differ. Report both if the study uses both objectives. If the
project requires one final rating, state the priority or multi-objective
decision rule.

## 7. OPF formulation and objective

Before interpreting the OPF results, inspect the case's generator cost
data and the OPF options. Document: - The objective function actually
minimized. - Whether generator cost curves were retained or changed. -
Whether branch limits were active. - Whether voltage and generator
reactive-power limits were enforced. - Solver and convergence settings.

If the objective is generator production cost, the resulting network
losses are outcome metrics, not necessarily the minimized objective. For
direct loss minimization, define and validate a suitable objective
explicitly, or use a transparent parameter sweep that selects the lowest
feasible calculated loss.

## 8. Comparative cases

The shared results include the following candidate comparison: - 0 MVAr
compensation. - 7.4 MVAr nominal capacitor input. - 8.0 MVAr nominal
capacitor input.

For each case, retain: - OPF success. - Active branch losses. - Reactive
branch-end sum (with its precise definition). - Bus 14 voltage. -
Minimum and maximum bus voltage. - Actual capacitor reactive
injection. - Number of voltage violations. - Number of generator Q-limit
violations. - Generator P and Q dispatch.

## 9. Loading-condition study

The planned loading study uses 80%, 100% and 120% loading. Define
precisely what is scaled: - Scale active and reactive demands together
by the same multiplier unless the project has a different approved
scenario. - Keep generator limits and voltage limits unchanged unless a
sensitivity scenario explicitly changes them. - State whether shunt
compensation is fixed in MVAr or scaled with load. - Run the same case
definitions and solver settings for each scenario.

For each load multiplier, run: 1. No compensation. 2. Selected capacitor
compensation. 3. Optionally, a second candidate rating if useful.

Record convergence, losses, voltage extrema, Bus 14 voltage, generator Q
dispatch and constraint violations. A failed or infeasible OPF must be
reported, not silently omitted.

## 10. Performance metrics

Percentage reduction in active loss: \[
%,`\Delta `{=tex}P\_{`\text{loss}`{=tex}} =
`\frac{P_{\text{loss,base}}-P_{\text{loss,comp}}}`{=tex}
{P\_{`\text{loss,base}`{=tex}}}`\times100`{=tex}. \]

Percentage reduction in the chosen reactive-loss metric: \[
%,`\Delta `{=tex}Q\_{`\text{metric}`{=tex}} =
`\frac{Q_{\text{metric,base}}-Q_{\text{metric,comp}}}`{=tex}
{Q\_{`\text{metric,base}`{=tex}}}`\times100`{=tex}. \]

Voltage improvement at Bus 14: \[
`\Delta `{=tex}V\_{14}=V\_{14,`\text{comp}`{=tex}}-V\_{14,`\text{base}`{=tex}}.
\]

Always retain units and sign conventions. If a metric increases after
compensation, report the increase honestly.

## 11. Reproducibility and data management

-   Save the exact `.m` scripts used for each result.
-   Save the original case identifier and modified case parameters.
-   Save raw MATPOWER result structures as `.mat` files.
-   Export summary tables as `.xlsx` or `.csv`.
-   Save figures as high-resolution `.png`.
-   Record date, MATLAB version, MATPOWER version and solver options.
-   Use descriptive filenames with scenario and date/version.
-   Avoid manual editing of numeric output after export.

## 12. Methodology flow

``` text
Start
  |
Load MATPOWER IEEE 14-bus case
  |
Inspect and document case data
  |
Apply documented generator setpoints / limits
  |
Run uncompensated AC PF / OPF
  |
Check convergence and operating constraints
  |
Select candidate compensation bus
  |
Sweep capacitor ratings
  |
For each rating: solve OPF, calculate metrics, check constraints
  |
Select feasible rating(s) using stated criterion
  |
Compare uncompensated and compensated cases
  |
Repeat at 80%, 100%, 120% loading
  |
Export tables, plots and raw data
  |
Interpret results and document limitations
  |
End
```
