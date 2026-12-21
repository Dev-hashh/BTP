# Report and Presentation Guide

## 1. Departmental requirements identified in the uploaded notice

The uploaded VII Semester B.Tech. Electrical Engineering Major Project-I
notice states: - Mid-Term Evaluation is by presentation and viva-voce
before the respective supervisor(s). - The presentation is limited to a
maximum of 10 slides. - A Major Project-I report is to be submitted,
duly signed by the supervisor(s). - The notice specifies one report copy
for the department and one copy for the supervisor.

The notice provided in the project files refers to an October 2026
evaluation and submission schedule. Confirm the current applicable dates
and any updated instructions with the department. Do not rely on an old
schedule for a future submission.

## 2. Recommended report structure

Follow the latest DTU/department template if one is provided. The
uploaded sample report suggests a conventional engineering-project
structure. A suitable structure is:

### Preliminary pages

1.  Cover page.
2.  Title page.
3.  Candidate declaration.
4.  Supervisor certificate.
5.  Acknowledgement.
6.  Abstract.
7.  Table of contents.
8.  List of figures.
9.  List of tables.
10. List of abbreviations and symbols.

Use the exact institutional wording and signature format required by the
department. Do not invent supervisor names, roll numbers or approval
statements.

### Chapter 1 --- Introduction

-   Background to reactive-power management.
-   Motivation and engineering problem.
-   Aim and objectives.
-   Scope and limitations.
-   Organisation of the report.

### Chapter 2 --- Literature Review and Theoretical Background

-   Active, reactive and apparent power.
-   Power factor.
-   Voltage and reactive-power relationship.
-   Network losses.
-   Conventional compensation.
-   FACTS-based compensation.
-   Capacitor placement and sizing research.
-   Research gap and project contribution.

### Chapter 3 --- System Modelling and Methodology

-   IEEE 14-bus test system.
-   MATPOWER and MATLAB environment.
-   Bus, generator, load and branch data.
-   Base-case assumptions.
-   AC power-flow method.
-   OPF formulation and objective.
-   Capacitor shunt model and sign convention.
-   Candidate location and rating sweep.
-   Constraint checks.
-   Loading scenarios.

### Chapter 4 --- Simulation Results

-   Base-case convergence and bus voltage profile.
-   Base-case losses and generator outputs.
-   Candidate-bus selection.
-   Capacitor sizing sweep.
-   Fine sizing.
-   OPF candidate comparison.
-   Voltage and Q-limit checks.
-   80%, 100% and 120% loading study (once completed).

### Chapter 5 --- Discussion

-   Explain the observed voltage changes.
-   Explain active and reactive loss changes.
-   Compare the candidate ratings.
-   Discuss generator reactive-power redispatch.
-   Discuss loading sensitivity.
-   Discuss trade-offs, limitations and practical relevance.

### Chapter 6 --- Conclusion and Future Work

-   Answer the research questions.
-   State the selected rating and selection criterion.
-   Summarise quantitative findings.
-   State limitations.
-   Recommend future work for Major Project-II.

### Back matter

-   References.
-   Appendices containing detailed data, code excerpts, extra graphs and
    parameter tables.

## 3. Abstract template

Write the abstract only after the final loading study and validation are
complete. It should briefly state: - The problem and motivation. - The
system and software used. - The methods performed. - The main verified
numerical findings. - The conclusion and scope limitation.

Do not insert provisional values into the final abstract.

## 4. Ten-slide mid-term presentation outline

The uploaded notice limits the presentation to a maximum of 10 slides. A
suggested sequence is:

1.  **Title and team details** --- approved title, student/group details
    and supervisor.
2.  **Background and problem statement** --- why reactive power matters.
3.  **Aim, objectives and scope** --- what the project is addressing.
4.  **Theory and compensation options** --- power factor, voltage
    support and capacitor banks.
5.  **IEEE 14-bus model** --- system diagram/data and MATLAB/MATPOWER
    setup.
6.  **Methodology** --- baseline, candidate selection, capacitor sweep
    and OPF.
7.  **Base-case findings** --- voltage profile and losses.
8.  **Compensation and sizing findings** --- rating curves and selected
    candidates.
9.  **Comparison and feasibility** --- before/after voltage, losses and
    constraints.
10. **Conclusion, pending work and future scope** --- loading study,
    limitations and next phase.

Keep each slide readable. Use plots with axis labels and units. Avoid
placing raw MATLAB screenshots with unreadably small text on slides.

## 5. Viva preparation topics

Be prepared to answer: - What is reactive power, and why is it needed? -
What is the difference between MW, MVAr and MVA? - What is power
factor? - Why does reactive power affect voltage? - Why was a shunt
capacitor chosen? - Why was Bus 14 selected? - What is the IEEE 14-bus
test system? - What is the difference between a slack, PV and PQ bus? -
What does per-unit mean? - What is the difference between load flow and
OPF? - What is the objective function in your OPF? - How are generator
reactive-power limits enforced? - Why does capacitor output vary with
voltage? - Why do active and reactive loss minima occur at different
ratings? - What do 80%, 100% and 120% loading represent? - What are the
limitations of a steady-state MATPOWER study? - What is planned for
Major Project-II?

## 6. Figure and table standards

-   Number figures and tables by chapter if the department template
    requires it.
-   Give each figure a clear caption.
-   Label axes with physical units.
-   Define p.u. values and the system base.
-   Include legends for multi-case plots.
-   Refer to every figure and table in the text.
-   Use consistent decimal places.
-   Do not use a graph as a substitute for reporting key numerical
    values.
-   Export final plots directly from MATLAB at publication-quality
    resolution.

## 7. Academic integrity

-   Cite all borrowed theory, figures, data and methods.
-   Do not copy text from the sample report.
-   Do not invent results, references, supervisor approvals or
    declarations.
-   Use the university's required similarity-check and formatting rules.
-   Keep raw scripts and exported data so reported values can be
    reproduced.
