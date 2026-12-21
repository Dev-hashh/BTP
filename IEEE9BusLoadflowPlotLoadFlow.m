% Code to plot simulation results from IEEE9BusLoadflow
%% Plot Description:
%
% The plots below show the load flow solution at the swing bus. The
% solution changes when the circuit breaker closes, increasing the total
% network load by 50MW.

% Copyright 2017-2023 The MathWorks, Inc.

% Generate new simulation results if they don't exist or if they need to be updated
if ~exist('simlog_IEEE9BusLoadflow', 'var') || ...
        simlogNeedsUpdate(simlog_IEEE9BusLoadflow, 'IEEE9BusLoadflow') 
    sim('IEEE9BusLoadflow')
    % Model StopFcn callback adds a timestamp to the Simscape simulation data log
end

% Reuse figure if it exists, else create new figure
if ~exist('h1_IEEE9BusLoadflow', 'var') || ...
        ~isgraphics(h1_IEEE9BusLoadflow, 'figure')
    h1_IEEE9BusLoadflow = figure('Name', 'IEEE9BusLoadflow');
end
figure(h1_IEEE9BusLoadflow)
clf(h1_IEEE9BusLoadflow)

% Get simulation results
simlog_t = simlog_IEEE9BusLoadflow.Bus1_16_5kV.Vt.series.time;
simlog_pu = simlog_IEEE9BusLoadflow.Bus1_16_5kV.Vt.series.values;
simlog_ph = simlog_IEEE9BusLoadflow.Bus1_16_5kV.ph.series.values('deg');
simlog_P  = simlog_IEEE9BusLoadflow.Bus1_16_5kV.P.series.values('MW');
simlog_Q  = simlog_IEEE9BusLoadflow.Bus1_16_5kV.Q.series.values('MW');
% Plot results
simlog_handles(1) = subplot(4, 1, 1);
plot(simlog_t, simlog_pu, 'LineWidth', 1)
title('Swing bus results')
axis([0 simlog_t(end) 1.0 1.05])
ylabel(sprintf('Voltage\n(pu)'))
grid on

simlog_handles(2) = subplot(4, 1, 2);
plot(simlog_t, simlog_ph, 'LineWidth', 1)
axis([0 simlog_t(end) -0.1 0.1])
ylabel(sprintf('Phase\n(degrees)'))
grid on

simlog_handles(3) = subplot(4, 1, 3);
plot(simlog_t, simlog_P(:,1), 'LineWidth', 1)
axis([0 simlog_t(end) 70 110])
ylabel(sprintf('Active power\n(MW)'))
grid on
xlabel('Time (s)')

simlog_handles(4) = subplot(4, 1, 4); %#ok<NASGU>
plot(simlog_t, simlog_Q(:,1), 'LineWidth', 1)
axis([0 simlog_t(end) 25 35])
ylabel(sprintf('Reactive power\n(Mvar)'))
grid on
xlabel('Time (s)')

% Remove temporary variables
clear simlog_t simlog_pu simlog_ph simlog_P simlog_Q  simlog_handles
