# IEEE 14-Bus Reactive Power Management --- Project Documentation

## Purpose

This documentation pack supports the B.Tech. Electrical Engineering
Major Project-I on reactive power management using the IEEE 14-bus test
system. The present MATLAB implementation uses **MATPOWER 8.1** for
numerical AC power-flow and optimal power-flow (OPF) studies.

This pack is a working project document, not a substitute for the final
institution-approved report. Update the student, group, supervisor,
dates, final simulation outputs, and references before submission.

## Project status at the time of preparation

### Completed according to the MATLAB outputs shared so far

-   Standard MATPOWER `case14` used as the starting network.
-   Generator voltage setpoints at Buses 6 and 8 set to 1.05 p.u. in the
    modified study case.
-   AC power-flow and OPF runs completed.
-   Bus 14 selected as the capacitor installation location for the
    sizing study.
-   Capacitor ratings swept over a coarse range and then a fine range.
-   OPF candidate cases compared for 0, 7.4 and 8.0 MVAr.
-   Voltage-limit and generator reactive-power-limit checks reported as
    passed for the final OPF candidate comparison.
-   Comparison plots and tabulated outputs generated.

### Pending / must be completed before final submission

-   Loading-condition analysis at 80%, 100% and 120%.
-   A consolidated and reproducible final run from the dedicated project
    folder.
-   Confirm exact interpretation of capacitor rating versus actual shunt
    reactive injection at the solved bus voltage.
-   Calculate and report power factor consistently if required by the
    final scope.
-   Verify all reported quantities and figures against saved MATLAB
    data.
-   Complete report, references, presentation (maximum 10 slides for the
    cited mid-term notice), and viva preparation.
-   Confirm with the supervisor whether a separate graphical
    Simulink/Simscape model is required.

## Suggested folder structure

``` text
IEEE14_Reactive_Power_Project/
├── README.md
├── 00_Project_Documents/
│   ├── PROJECT_OVERVIEW.md
│   ├── THEORY_AND_LITERATURE_REVIEW.md
│   ├── METHODOLOGY.md
│   ├── MATLAB_SIMULATION_GUIDE.md
│   ├── RESULTS_AND_ANALYSIS.md
│   ├── VALIDATION_AND_LIMITATIONS.md
│   ├── REPORT_AND_PRESENTATION_GUIDE.md
│   └── TODO_AND_PROGRESS.md
├── 01_Base_Case/
├── 02_System_Model/
├── 03_Compensation/
├── 04_OPF_Analysis/
├── 05_Loading_Analysis/
└── 06_Results/
    ├── Graphs/
    ├── Data/
    └── Summary/
```

Keep original MATPOWER case files untouched. Store modified cases and
scripts in this project directory. Never treat the MathWorks IEEE 9-bus
example as the IEEE 14-bus project model.

## How to use these documents

1.  Read `PROJECT_OVERVIEW.md` to establish the scope.
2.  Use `THEORY_AND_LITERATURE_REVIEW.md` for the technical foundation
    and literature-review structure.
3.  Follow `METHODOLOGY.md` and `MATLAB_SIMULATION_GUIDE.md` when
    rerunning the study.
4.  Update `RESULTS_AND_ANALYSIS.md` only from verified exported data.
5.  Record differences and unresolved assumptions in
    `VALIDATION_AND_LIMITATIONS.md`.
6.  Use `TODO_AND_PROGRESS.md` as the live task tracker.
7.  Follow `REPORT_AND_PRESENTATION_GUIDE.md` for academic submission
    preparation.

## Important integrity note

The numerical values in this pack are transcribed from screenshots
supplied during the project conversation. They should be rechecked
against the original MATLAB tables or exported spreadsheet before being
used in a signed report. Do not manufacture missing results, citations,
test conditions, or supervisor approvals.
