# Project Overview

## Working title

**Reactive Power Management and Optimal Capacitor Compensation in the
IEEE 14-Bus Power System**

The final title should be approved by the project supervisor and should
match the approved project registration, if one exists.

## 1. Background

An AC power system must supply active power to perform useful work and
reactive power to establish electric and magnetic fields in equipment
such as motors, transformers and transmission lines. Reactive power does
not represent net energy converted into useful work over a complete AC
cycle, but its transport affects current, voltage profile, equipment
loading and network losses.

Insufficient local reactive support can contribute to voltage reduction
and increased current. Excessive compensation can cause overvoltage or
undesirable operating conditions. Reactive power therefore needs to be
managed while respecting generator capability and bus-voltage limits.

## 2. Problem statement

The project investigates how shunt capacitor compensation at a selected
bus affects the steady-state operation of the IEEE 14-bus test system.
The study uses MATPOWER to solve AC power flow and OPF cases, examines
capacitor ratings, and compares network performance before and after
compensation.

The core engineering problem is to determine whether a suitably selected
capacitor location and rating can reduce active and reactive network
losses and improve the voltage profile without violating operating
constraints.

## 3. Aim

To model and analyse the IEEE 14-bus power system in MATLAB using
MATPOWER, apply shunt capacitor compensation, and evaluate its effect on
bus voltages, power losses, generator reactive-power dispatch and
operating-limit compliance.

## 4. Objectives

1.  Review active, reactive and apparent power and their relationship.
2.  Explain power factor and its operational significance.
3.  Study the influence of reactive-power demand and support on voltage
    and losses.
4.  Review conventional and advanced reactive-power compensation
    methods.
5.  Develop a numerical model of the IEEE 14-bus system using MATPOWER.
6.  Perform uncompensated AC load-flow analysis.
7.  Identify candidate buses for reactive-power support.
8.  Model shunt capacitor compensation at a selected bus.
9.  Carry out capacitor-rating sensitivity and sizing studies.
10. Compare voltage profiles, active losses and reactive losses before
    and after compensation.
11. Check bus-voltage and generator reactive-power constraints.
12. Study performance under multiple loading levels.
13. Identify limitations and possible extensions for Major Project-II.

## 5. Scope

### Included

-   Standard IEEE 14-bus test case as represented by MATPOWER `case14`.
-   Steady-state, balanced, positive-sequence network analysis.
-   AC power-flow calculations.
-   AC OPF calculations.
-   Shunt capacitor representation using the MATPOWER bus shunt
    susceptance field.
-   Bus 14 capacitor sizing, with the currently studied candidate
    ratings including 7.4 MVAr and 8.0 MVAr.
-   Voltage, loss and generator reactive-power comparisons.
-   Loading sensitivity at 80%, 100% and 120% (pending).

### Not automatically included

-   Electromagnetic transient studies.
-   Detailed switching transient or harmonic analysis.
-   Protection coordination.
-   Physical capacitor-bank design, insulation coordination or
    procurement.
-   Dynamic voltage stability unless added as a separately approved
    extension.
-   A graphical Simulink/Simscape network unless the supervisor requires
    it.

## 6. Research questions

-   How does reactive-power compensation affect the IEEE 14-bus voltage
    profile?
-   Which candidate capacitor location provides a useful reduction in
    network losses?
-   How does capacitor rating affect active loss, reactive loss and the
    voltage at the compensated bus?
-   Does the selected compensation remain feasible under different
    loading conditions?
-   How do generator reactive-power limits and bus-voltage limits affect
    the optimum operating point?

## 7. Expected outcomes

The project is expected to produce: - A reproducible MATPOWER IEEE
14-bus model. - Uncompensated and compensated operating-point data. -
Capacitor-rating sensitivity curves. - A documented selection of
capacitor location and rating based on explicit criteria. -
Voltage-profile and loss-comparison plots. - Constraint-check tables. -
Loading-condition comparisons. - A discussion of model assumptions,
numerical limitations and possible future work.

## 8. Tools

-   MATLAB R2026b (as installed in the project environment).
-   MATPOWER 8.1.
-   Microsoft Excel or compatible spreadsheet software for tabulation.
-   MATLAB plotting and table-export functions.

MATPOWER performs numerical power-system analysis within MATLAB. It is
not the same as building a physical circuit model in Simulink/Simscape.
Confirm the required simulation format with the supervisor.

## 9. Success criteria

The study is considered technically complete when: - The selected test
case loads and solves reproducibly. - The uncompensated and compensated
cases converge. - The capacitor model and sign convention are
documented. - The loss and voltage metrics are calculated
consistently. - Voltage and generator reactive-power constraints are
checked. - The rating-selection criterion is stated and justified. -
Loading sensitivity is completed. - All figures and tables can be
regenerated from saved scripts and data.
