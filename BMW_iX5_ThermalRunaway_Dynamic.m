%% ========================================================================
%  BMW iX5 Dynamic Thermal Runaway Simulation (Clean ASCII Version)
%  Author: Saurabh Patankar
%  Compatible with MATLAB R2025b or any base MATLAB installation
% ========================================================================

clc; clear; close all;

%% === STEP 1: Base Battery Parameters ====================================
V_nom    = 400;             % [V]
E_usable = 105.2e3;         % [Wh]
C_nom    = E_usable / V_nom; % [Ah]
Tamb     = 25;              % [degC] ambient temperature
mass     = 600;             % [kg]
Cp       = 900;             % [J/kg*K]

fprintf('--- BMW iX5 Dynamic Thermal Model ---\n');
fprintf('Nominal voltage %.0f V | Mass %.0f kg | Ambient %.1f degC\n',...
        V_nom, mass, Tamb);

%% === STEP 2: Time Vector and Initialization =============================
dt    = 0.1;                % [s] simulation step
t_end = 1800;               % [s] total simulation time (30 min)
t     = 0:dt:t_end;
n     = length(t);

T     = zeros(1,n);         % temperature array
T(1)  = Tamb;               % initial temperature
SOC   = ones(1,n);          % state of charge (normalized)

%% === STEP 3: Dynamic Current Profile ===================================
% Variable current to simulate mixed drive + fault event
I_load = 300 + 200*sin(2*pi*t/600);    % oscillates between 100–500 A
I_load(t > 1000 & t < 1050) = 700;     % overcurrent pulse

%% === STEP 4: Temperature-Dependent Parameters ==========================
% Internal resistance grows with temperature
R0    = 0.0045;             % [ohm]
alpha = 0.007;              % [1/degC] resistance temperature coefficient

% Cooling coefficient increases with temperature (fan activation)
h0 = 30;                    % [W/K] base cooling
h1 = 4;                     % [W/K^2] added cooling when T > 40 degC

% Reaction (runaway) parameters
A_rxn = 8;                  % [W] base exothermic rate
B_rxn = 0.25;               % [1/K] exponential sensitivity
Tcrit = 150;                % [degC] runaway onset temperature
Tmax  = 600;                % [degC] cutoff for safety stop

%% === STEP 5: Simulation Loop ===========================================
for k = 1:n-1

    % 1. Temperature-dependent internal resistance
    R_int = R0 * (1 + alpha*(T(k) - 25));

    % 2. Adaptive cooling coefficient
    if T(k) > 40
        hA = h0 + h1*(T(k) - 40);
    else
        hA = h0;
    end

    % 3. Joule heating
    Q_elec = (I_load(k)^2) * R_int;

    % 4. Exothermic reaction (only after T > Tcrit)
    if T(k) > Tcrit
        Q_rxn = A_rxn * exp(B_rxn*(T(k) - Tcrit));
    else
        Q_rxn = 0;
    end

    % 5. Cooling losses
    Q_cool = hA * (T(k) - Tamb);

    % 6. Temperature update
    dTdt = (Q_elec + Q_rxn - Q_cool) / (mass * Cp);
    T(k+1) = T(k) + dTdt * dt;

    % 7. SOC decay (approximate discharge)
    SOC(k+1) = max(SOC(k) - abs(I_load(k))*dt/(C_nom*3600), 0);

    % 8. Safety stop if runaway
    if T(k+1) > Tmax
        disp(['Thermal runaway reached ', num2str(T(k)), ...
              ' degC at t = ', num2str(t(k)), ' s']);
        T(k+1:end) = NaN;
        SOC(k+1:end) = NaN;
        break
    end
end

%% === STEP 6: Visualization =============================================
figure('Name','BMW iX5 Dynamic Thermal Runaway','NumberTitle','off','Color','w');

subplot(3,1,1)
plot(t, I_load, 'LineWidth', 1.5);
grid on;
ylabel('Current [A]');
title('Dynamic Load Profile');

subplot(3,1,2)
plot(t, T, 'r', 'LineWidth', 2); hold on; grid on;
yline(Tcrit, '--b', 'Tcrit = 150 degC', 'LineWidth', 1);
xlabel('Time [s]');
ylabel('Temperature [degC]');
title('Temperature Evolution (Thermal Runaway Simulation)');
legend('Temperature', 'Tcrit', 'Location', 'northwest');

subplot(3,1,3)
plot(t, SOC*100, 'k', 'LineWidth', 1.5);
grid on;
xlabel('Time [s]');
ylabel('SOC [%]');
title('State of Charge vs Time');

disp('Simulation complete.');
