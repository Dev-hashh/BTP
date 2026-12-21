# Validation, Assumptions and Limitations

## 1. Why validation is necessary

A successful numerical solver run only indicates that the mathematical
problem solved under the supplied data and options. It does not prove
that the input model represents the intended physical system or that all
operating constraints are satisfied.

This project has produced results at different stages using different
solution modes and case modifications. A final controlled rerun is
essential.

## 2. Network-data identity

The MATLAB implementation uses MATPOWER `case14`. The earlier Python
implementation used a Pandapower built-in IEEE 14-bus network and
included modifications to generator setpoints and reactive-power limits.

Do not assume the two software cases are numerically identical.
Compare: - Bus numbering and bus types. - Base MVA and base kV values. -
Load P and Q at every bus. - Generator P, Q, voltage setpoints and
limits. - Branch resistance, reactance and charging. - Transformer tap
ratios and phase shifts. - Shunt elements. - Branch status and ratings.

Any comparison between Python and MATLAB is meaningful only after these
items and the operating conditions are reconciled. The project has
chosen to continue with MATLAB-only results for the present
implementation; Python values should not be used as MATLAB validation
unless a deliberate cross-tool comparison is later approved.

## 3. Power flow versus OPF

`runpf` solves a power-flow problem for specified controls and
injections. `runopf` solves an optimization problem using an objective
function and constraints.

Their results can differ because OPF may change generator dispatch and
control variables. Do not compare an uncompensated `runpf` case against
a compensated `runopf` case and attribute all differences to the
capacitor.

For every comparison, use: - The same network case. - The same load
level. - The same generator settings and limits. - The same solution
class (PF or OPF). - The same objective and constraints where OPF is
used. - The same loss-calculation convention.

## 4. OPF objective

The OPF output must be interpreted in light of the objective function
configured in the case's `gencost` matrix and solver options. Standard
MATPOWER case data may use generator production cost as its objective.
In that situation, a lower network loss is an observed result, not
necessarily the optimized objective.

If loss minimization is the intended research objective, implement or
justify an objective that explicitly minimizes the selected loss metric,
or clearly describe the rating sweep as an external loss-based selection
process. Verify the actual objective before finalizing the project
title, methodology and claims.

## 5. Shunt sign convention and rating

MATPOWER's bus `BS` field represents shunt susceptance. Under MATPOWER
convention, positive shunt susceptance is capacitive. The actual
reactive injection depends on bus voltage squared.

The script should distinguish: - Nominal capacitor rating at the
specified reference voltage. - `BS` value entered in MATPOWER. - Actual
reactive injection at the solved bus voltage.

A mismatch between nominal rating and actual injection is not
necessarily an error, but the conversion must be correct and clearly
explained. Verify the base MVA and units. Do not call an entered `BS`
value an MVAr rating unless the conversion has been checked.

## 6. Voltage limits

The shared OPF candidate table reports a configured voltage range of
0.94--1.06 p.u. and no violations in the final three candidate cases.
Other earlier operating-case screenshots show Bus 1 above the upper
limit in a different run.

This reinforces the need to report the exact run and constraints. A
solver can converge while a voltage limit is violated if the limit was
not enforced in that calculation or if the output being inspected is not
the constrained OPF result.

## 7. Generator reactive-power limits

Generator Q limits may cause PV-to-PQ bus conversion during power flow.
In OPF, reactive-power outputs are constrained by the model and solver
formulation.

For each final case: - Report online generator Q values. - Compare them
with Qmin and Qmax. - Count any violations using a numerical
tolerance. - State whether the solver enforced these limits directly. -
Do not rely only on a printed generic success message.

## 8. Meaning of reactive losses

The sum of branch-end reactive powers is not always a simple measure of
reactive energy dissipated as heat. Line charging and transformer shunt
effects can influence the sum. Label it as "sum of branch-end reactive
powers" or define the exact metric used by the script. If a more
specific reactive-loss measure is used, document its derivation.

## 9. Loading study assumptions

For 80%, 100% and 120% cases, specify whether both P and Q demand are
scaled. Specify whether capacitor rating remains fixed and whether
generator limits remain fixed. If the system is infeasible at a loading
level, report that as a result rather than adjusting limits without
explanation.

## 10. Scope limitations

The present study is steady-state and balanced. It does not establish: -
Transient stability improvement. - Small-signal stability improvement. -
Harmonic performance. - Switching transient behaviour. -
Protection-system adequacy. - Detailed physical capacitor-bank sizing,
switching, losses, lifetime or cost. - Real-grid operational
suitability.

The IEEE 14-bus network is a benchmark test system, not a complete model
of a specific utility network.

## 11. Validation checklist

-   [ ] MATPOWER version and case source recorded.
-   [ ] Original `case14` preserved.
-   [ ] Modified bus and generator data exported.
-   [ ] Base MVA and bus numbering checked.
-   [ ] OPF objective inspected and documented.
-   [ ] Capacitor conversion and sign verified.
-   [ ] Actual shunt injection calculated at solved voltage.
-   [ ] PF and OPF comparisons separated.
-   [ ] Voltage limits checked in every final case.
-   [ ] Generator Q limits checked in every final case.
-   [ ] Loss calculation definition stated.
-   [ ] 80%, 100%, 120% load scaling documented.
-   [ ] Final tables regenerated from scripts.
