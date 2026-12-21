# Results and Analysis --- Current MATLAB Findings

## 1. Status and source of values

This document records values visible in MATLAB screenshots shared during
the project conversation. They are provisional transcriptions, not a
replacement for the original exported MATLAB tables. Recheck all digits
and units against the saved `.xlsx` or `.mat` outputs before final
submission.

The results below refer to the MATPOWER IEEE 14-bus OPF candidate
comparison. They should not be mixed with earlier power-flow runs that
used different settings or solver modes.

## 2. Candidate comparison

The final candidate comparison screenshot reports:

  Quantity                               0 MVAr   7.4 MVAr   8.0 MVAr
  ------------------------------------ -------- ---------- ----------
  Active loss (MW)                       9.2872     9.2316     9.2319
  Reactive branch-loss metric (MVAr)     14.828     14.665     14.664
  Bus 14 voltage (p.u.)                  1.0239     1.0405     1.0418
  Actual capacitor injection (MVAr)           0      8.011     8.6833
  Minimum bus voltage (p.u.)             1.0145     1.0152     1.0153
  Maximum bus voltage (p.u.)             1.0600     1.0600     1.0600
  Voltage violations                          0          0          0
  Generator Q-limit violations                0          0          0
  OPF success                              true       true       true

The actual shunt injection is greater than the nominal rating shown in
the first column of the compensated cases. This must be checked against
the exact MATPOWER shunt conversion and voltage-squared relationship
before the final report describes the bank rating.

## 3. Percentage changes

From the comparison screenshot:

  Case         Active-loss reduction   Reactive-metric reduction
  ---------- ----------------------- ---------------------------
  7.4 MVAr                  0.59915%                     1.0999%
  8.0 MVAr                  0.59521%                     1.1068%

The 7.4 MVAr candidate has the lowest active loss among these three
candidates. The 8.0 MVAr candidate has the lowest reported reactive
branch-end metric and the highest Bus 14 voltage.

These reductions are modest in percentage terms. The report should state
both absolute and percentage changes and avoid overstating the
improvement.

## 4. Fine OPF capacitor sizing

The coarse OPF sweep over 0--10 MVAr reported: - Minimum active loss at
7.5 MVAr: approximately 9.231572 MW. - Minimum reactive metric at 8.0
MVAr: approximately 14.663878 MVAr.

The fine sweep over approximately 7.0--8.5 MVAr reported: - Minimum
active loss at 7.4 MVAr: approximately 9.231564 MW. - Minimum reactive
metric at 8.0 MVAr: approximately 14.663878 MVAr.

The fine active-loss curve is shallow near its minimum. The difference
between neighbouring ratings is small, so rating precision should not be
overstated. Practical capacitor-bank step sizes, losses, cost and
uncertainty may matter more than the last decimal place.

## 5. Voltage profile

The final voltage-profile comparison indicates that the compensated
cases raise voltages at several load-side buses, particularly toward the
lower-numbered remote/load buses shown in the plot and at Bus 14. The
reported minimum voltage changes from 1.0145 p.u. to 1.0152--1.0153 p.u.

The maximum voltage remains 1.06 p.u. in the displayed candidate table.
All reported buses satisfy the configured 0.94--1.06 p.u. limits for
these OPF cases.

The report should include a full 14-bus table of base and compensated
voltage magnitudes, not only the Bus 14 value.

## 6. Generator dispatch

The candidate comparison screenshot reports generator active/reactive
dispatch for buses 1, 2, 3, 6 and 8. Compensation changes the reactive
dispatch among generators. The screenshot's Q-limit check reports zero
violations.

Transcribe the full generator dispatch from the exported table and
include Qmin/Qmax. Explain that the OPF redistributes reactive output
subject to generator capability and network constraints.

## 7. Interpretation

The results support the following cautious conclusions: 1. Shunt
compensation at Bus 14 improves its voltage in the studied OPF cases. 2.
Both candidate capacitor settings reduce the reported active-loss and
reactive branch-end metrics relative to the uncompensated case. 3. The
active-loss and reactive-metric minima do not occur at exactly the same
rating. 4. The studied cases converge and satisfy the displayed voltage
and generator Q limits. 5. The final rating depends on the chosen
objective and practical constraints; the lowest value of one metric
alone does not determine a universally best engineering solution.

## 8. Important distinction between earlier studies

Earlier screenshots in the project conversation show other numerical
results, including: - A power-flow/capacitor sweep with active losses
around 13.3 MW and reactive branch-end values around 30 MVAr. - An
operating-case verification with a slack-bus voltage above the
configured upper limit. - An OPF result with active losses around 9.29
MW.

These are not interchangeable. They reflect different model settings,
solver procedures, constraints or stages of analysis. The final report
must identify the exact case and method for every table and graph. Use
one controlled set of final scripts to regenerate the definitive
results.

## 9. Pending results section

Do not fill this section until the loading study has been run and
verified.

  ---------------------------------------------------------------------------------
  Loading   Case               Active   Reactive  Minimum V  Maximum V   Violations
                            loss (MW)     metric     (p.u.)     (p.u.) 
                                          (MVAr)                       
  --------- -------------- ---------- ---------- ---------- ---------- ------------
  80%       No                    ---        ---        ---        ---          ---
            compensation                                               

  80%       Selected              ---        ---        ---        ---          ---
            capacitor                                                  

  100%      No                    ---        ---        ---        ---          ---
            compensation                                               

  100%      Selected              ---        ---        ---        ---          ---
            capacitor                                                  

  120%      No                    ---        ---        ---        ---          ---
            compensation                                               

  120%      Selected              ---        ---        ---        ---          ---
            capacitor                                                  
  ---------------------------------------------------------------------------------

## 10. Figures to include

-   IEEE 14-bus uncompensated voltage profile.
-   Candidate-bus sensitivity comparison.
-   Active loss versus capacitor rating.
-   Reactive branch-end metric versus capacitor rating.
-   Bus 14 voltage versus capacitor rating.
-   Base versus compensated 14-bus voltage profile.
-   Active and reactive loss comparison.
-   Loading-condition comparison plots (pending).

Every figure needs a number, descriptive caption, axes with units,
legend where needed, and a discussion in the text.
