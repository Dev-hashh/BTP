# Project To-Do List and Progress Tracker

## Status key

-   `[x]` Completed according to available project evidence.
-   `[ ]` Pending.
-   `[!]` Requires verification or supervisor confirmation.

Update this file after every substantial simulation or documentation
session.

## A. Theory and literature review

-   [ ] Explain active, reactive and apparent power.
-   [ ] Explain power factor and its importance.
-   [ ] Explain reactive power, voltage profile and network losses.
-   [ ] Review shunt capacitors and reactors.
-   [ ] Review synchronous condensers.
-   [ ] Review SVC and STATCOM.
-   [ ] Review capacitor placement and sizing methods.
-   [ ] Verify and cite the uploaded reactive-power review paper.
-   [ ] Add primary references with correct bibliographic details.
-   [ ] Identify the research gap and project contribution.

## B. MATLAB and network model

-   [x] MATLAB R2026b installed.
-   [x] MATPOWER 8.1 installation tested.
-   [x] IEEE 14-bus `case14` used in MATLAB.
-   [x] Generator voltage setpoints at Buses 6 and 8 set to 1.05 p.u. in
    the project study.
-   \[!\] Verify MATPOWER paths from the dedicated project folder.
-   [ ] Preserve an untouched copy of original `case14`.
-   [ ] Export and archive final modified case parameters.
-   [ ] Document bus, generator, load and branch data.
-   [ ] Verify base MVA, shunt units and sign convention.
-   [ ] Inspect and document the OPF objective function.

## C. Base-case analysis

-   [x] Base-case voltage-profile graph generated.
-   [x] Base-case power-flow/OPF outputs generated at different stages.
-   \[!\] Select and regenerate one definitive baseline using the same
    method as the compensated cases.
-   [ ] Export complete 14-bus voltage magnitude and angle table.
-   [ ] Export generator P/Q table.
-   [ ] Export branch-flow and loss table.
-   [ ] Check voltage and generator Q limits.
-   [ ] Save raw MATPOWER result structure.

## D. Reactive compensation

-   [x] Bus 14 used as the principal capacitor candidate.
-   [x] Candidate-bus sensitivity analysis performed in an earlier study
    stage.
-   [x] Coarse capacitor sweep performed.
-   [x] Fine capacitor sweep performed.
-   [x] 7.4 MVAr and 8.0 MVAr OPF candidates compared.
-   \[!\] Verify nominal rating to MATPOWER `BS` conversion.
-   \[!\] Verify actual capacitor injection calculation.
-   [ ] Document why Bus 14 was selected and whether other buses were
    compared under identical OPF criteria.
-   [ ] State the final selection criterion and preferred rating.

## E. Final comparative analysis

-   [x] OPF candidate comparison completed for 0, 7.4 and 8.0 MVAr.
-   [x] Candidate voltage and generator Q-limit checks reported as
    satisfied.
-   [x] Active-loss comparison generated.
-   [x] Reactive branch-end metric comparison generated.
-   [x] Voltage-profile comparison generated.
-   [ ] Regenerate final figures from the final controlled scripts.
-   [ ] Export definitive summary tables.
-   [ ] Confirm all percentage calculations independently.
-   [ ] Ensure PF and OPF results are not mixed.

## F. Loading-condition analysis

-   [ ] Define whether P and Q loads are both scaled.
-   [ ] Define whether capacitor rating remains fixed at each load
    level.
-   [ ] Run 80% uncompensated case.
-   [ ] Run 80% compensated case.
-   [ ] Run 100% uncompensated case.
-   [ ] Run 100% compensated case.
-   [ ] Run 120% uncompensated case.
-   [ ] Run 120% compensated case.
-   [ ] Check solver convergence for every scenario.
-   [ ] Check bus-voltage limits for every scenario.
-   [ ] Check generator reactive-power limits for every scenario.
-   [ ] Compare losses and voltage profiles.
-   [ ] Export loading-study tables and graphs.

## G. Documentation and submission

-   [ ] Confirm current department report template and deadlines.
-   [ ] Confirm supervisor and student details.
-   [ ] Prepare abstract after final results.
-   [ ] Write introduction.
-   [ ] Complete literature review and citations.
-   [ ] Write system modelling and methodology.
-   [ ] Write results and discussion.
-   [ ] Write conclusion and future work.
-   [ ] Add references and appendices.
-   [ ] Prepare maximum-10-slide mid-term presentation if applicable.
-   [ ] Prepare viva questions and answers.
-   [ ] Obtain supervisor review and required signatures.
-   [ ] Archive source code, case data, raw results and final report.

## H. Supervisor confirmation

-   [ ] Confirm whether MATLAB/MATPOWER numerical simulation is
    sufficient.
-   [ ] Confirm whether a separate Simulink/Simscape graphical model is
    required.
-   [ ] Confirm the approved project title and scope.
-   [ ] Confirm report formatting and current submission requirements.

## Immediate next actions

1.  Create and use the dedicated `IEEE14_Reactive_Power_Project` folder.
2.  Move project-authored MATLAB scripts out of the MathWorks
    `IEEE9BusLoadflowExample` folder. Do not move or modify MathWorks
    example files.
3.  Verify the exact MATPOWER case, shunt conversion and OPF objective.
4.  Run the 80%, 100% and 120% loading study with consistent settings.
5.  Export the final tables and figures.
