# Theoretical Foundation and Literature Review

## 1. Introduction

Reactive-power management is an important part of secure and economical
AC power-system operation. Reactive-power demand arises from the
magnetic and electric fields of inductive and capacitive equipment.
Since reactive power influences current and voltage, its location and
supply have a direct bearing on network performance.

This chapter outline provides the theory required for the project. Add
properly verified citations from textbooks, journal papers, standards
and the MATPOWER documentation before submitting the final report.

## 2. Active, reactive and apparent power

For sinusoidal voltage and current with RMS magnitudes (V) and (I), and
phase displacement (`\phi`{=tex}):

-   Active power: (P = VI`\cos`{=tex}`\phi`{=tex}), measured in watts
    (W).
-   Reactive power: (Q = VI`\sin`{=tex}`\phi`{=tex}), measured in
    volt-amperes reactive (var).
-   Apparent power: (S = VI), measured in volt-amperes (VA).

For a single-phase sinusoidal system: \[ S^2=P^2+Q\^2 \] and \[
`\text{power factor}`{=tex}=`\cos`{=tex}`\phi`{=tex}=`\frac{P}{S}`{=tex}.
\]

For balanced three-phase systems, using line-to-line RMS voltage and
line current: \[ P=`\sqrt{3}`{=tex}V_L
I_L`\cos`{=tex}`\phi`{=tex},`\quad`{=tex} Q=`\sqrt{3}`{=tex}V_L
I_L`\sin`{=tex}`\phi`{=tex},`\quad`{=tex} S=`\sqrt{3}`{=tex}V_L I_L. \]

The sign of reactive power depends on the adopted convention. Inductive
loads normally absorb reactive power; capacitive devices normally supply
reactive power to the network.

## 3. Power factor

Power factor is the ratio of active power to apparent power. For
sinusoidal conditions it is the cosine of the phase angle between
voltage and current.

A low lagging power factor means more current is required to transfer
the same active power. Higher current can increase (I\^2R) losses and
voltage drops and can use up the current or apparent-power capacity of
equipment.

Capacitor banks can locally supply part of an inductive load's
reactive-power requirement. This can reduce reactive power drawn from
upstream sources. The amount of correction must be selected carefully:
overcompensation can create leading power factor and voltage rise.

For non-sinusoidal waveforms, displacement power factor and true power
factor are not identical. The present MATPOWER steady-state study uses
the fundamental-frequency network model and does not constitute a
harmonic study.

## 4. Reactive power and voltage

Reactive power and voltage are coupled in AC networks. In a simplified
transmission-system interpretation, reactive-power injection near a bus
can support its voltage, while reactive-power absorption can depress
voltage. The exact response depends on network impedance, topology,
active-power transfer, generator controls and operating constraints.

A shunt capacitor provides reactive injection that varies approximately
with the square of its terminal voltage: \[ Q_C `\propto `{=tex}V\^2. \]
Thus the actual output of a fixed shunt capacitor is not generally equal
to its nominal MVAr rating at every operating voltage.

The relationship is nonlinear in a meshed AC network. AC power-flow or
OPF calculations are therefore used to evaluate the system response.

## 5. Network losses

The principal resistive active-power loss in a branch is associated with
current flowing through resistance. Reactive power also contributes to
current magnitude and therefore can indirectly affect active losses.

A common MATPOWER branch-loss calculation is based on the sum of the
real powers at the two ends of each branch: \[
P\_{`\text{loss,total}`{=tex}}=`\sum`{=tex}*{`\ell`{=tex}}(P*{F,`\ell`{=tex}}+P\_{T,`\ell`{=tex}}).
\] The corresponding reactive branch-end sum is: \[
Q\_{`\text{branch sum}`{=tex}}=`\sum`{=tex}*{`\ell`{=tex}}(Q*{F,`\ell`{=tex}}+Q\_{T,`\ell`{=tex}}).
\]

The reactive branch-end sum is a network accounting quantity and should
be described precisely. It may include the effects of branch charging
and transformer models; it should not automatically be described as pure
dissipative "reactive loss." State the exact calculation used in the
MATLAB scripts.

## 6. Reactive-power compensation techniques

### 6.1 Shunt capacitor banks

Shunt capacitors supply reactive power locally and are widely used for
power-factor correction and voltage support. They are relatively simple
and economical. Their output depends on bus voltage, and switched steps
may be used in practical installations.

### 6.2 Shunt reactors

Shunt reactors absorb reactive power and are commonly used to control
overvoltage, particularly under light-load or long-line conditions.

### 6.3 Synchronous condensers

A synchronous condenser is a synchronous machine operated without
mechanical load to provide controllable reactive-power support. It can
supply or absorb reactive power within its capability and can contribute
dynamic voltage support.

### 6.4 SVC

A Static Var Compensator uses thyristor-controlled or switched reactive
elements to vary shunt reactive compensation. Its output can respond to
voltage conditions, subject to its control and operating limits.

### 6.5 STATCOM

A Static Synchronous Compensator is a voltage-source-converter-based
device capable of fast reactive-current control. It is useful for
dynamic voltage support but is more complex than a fixed capacitor bank.

### 6.6 Series compensation

Series capacitors alter effective line reactance and can influence power
transfer and voltage regulation. They are distinct from the shunt
capacitor bank studied in this project.

## 7. Power-flow analysis

An AC power-flow solution determines bus-voltage magnitudes and angles
consistent with specified generation, load and network parameters. The
bus types are generally:

-   Slack/reference bus: balances system active and reactive power
    mismatch and establishes the voltage-angle reference.
-   PV bus: specified active power and voltage magnitude, with reactive
    power determined by the solution subject to generator limits.
-   PQ bus: specified active and reactive load, with voltage magnitude
    and angle determined by the solution.

When generator reactive-power limits are enforced, a PV bus may be
converted to a PQ bus if its reactive output reaches a limit. This can
change the voltage profile and the identity of the reference bus in
implementations that apply limit enforcement.

## 8. Optimal power flow

OPF determines an operating point that optimizes a defined objective
while satisfying network equations and operating constraints. Depending
on the formulation, constraints can include: - Generator active-power
limits. - Generator reactive-power limits. - Bus-voltage limits. -
Branch thermal limits. - Power-balance equations. - Control-variable
limits.

The project uses MATPOWER `runopf`. The precise objective function and
cost data must be inspected in the case file and documented. Do not
assume that an OPF minimizes network losses unless the objective
function has explicitly been configured to do so. Standard case14 cost
data may represent generator production cost rather than direct loss
minimization.

## 9. Per-unit system

The per-unit system expresses electrical quantities relative to selected
base values. For a three-phase system, typical bases include base
apparent power and base voltage. Per-unit values simplify calculations
across transformers with different voltage levels.

MATPOWER case data stores bus voltage magnitudes in p.u., angles in
degrees, and power quantities in MW/MVAr on the case's base MVA
convention.

## 10. Literature-review structure

The final literature review should compare, rather than merely list,
prior work. Organise it as follows:

1.  Reactive-power fundamentals and voltage control.
2.  Conventional compensation using capacitor banks and reactors.
3.  Synchronous condensers and FACTS devices.
4.  Optimal capacitor placement and sizing methods.
5.  IEEE test-bus applications and MATPOWER-based studies.
6.  Research gap addressed by this project.

For each paper, record: - Full author list. - Exact paper title. -
Journal/conference and publisher. - Year, volume, issue and page numbers
where applicable. - DOI or stable publisher URL. - System studied and
method used. - Main findings relevant to this project. - Limitations or
assumptions.

Do not cite an article based only on its title or an unverified search
snippet. The uploaded review paper can be used as a starting source, but
its bibliographic entries and claims must be checked against the
original publications.

## 11. Suggested authoritative references to verify and cite

-   MATPOWER User's Manual and MATPOWER technical documentation for case
    formats, AC power flow and OPF.
-   A recognised power-system analysis textbook for load flow, per-unit
    quantities, power factor and voltage control.
-   IEEE publications and peer-reviewed journal papers on shunt
    compensation, capacitor placement and reactive-power optimization.
-   Relevant grid-code or standards documents if the report discusses
    practical voltage limits.

Complete the bibliography with exact editions, publication details and
access dates where required by the department.
