%% ========================================================================
%  BMW iX5 Battery Thermal Runaway Simulation (Clean ASCII Version)
%  Author: Saurabh Patankar
%  Compatible with MATLAB R2025b or any base MATLAB installation
% ========================================================================

clc; clear; close all;

%% === STEP 1: Basic Battery Pack Parameters ==============================
V_nom    = 400;            % [V] nominal voltage
E_usable = 105.2e3;        % [Wh] usable energy (~111.5 kWh total)
C_nom    = E_usable / V_nom; % [Ah]
R_int    = 0.005;          % [ohm]
I_load   = 300;            % [A] constant discharge current
Tamb     = 25;             % [degC]
mass     = 600;            % [kg]
Cp       = 900;            % [J/kg*K]
hA       = 50;             % [W/K]

fprintf('--- BMW iX5 Battery Parameters ---\n');
fprintf('Nominal Voltage: %.0f V\nPack Resistance: %.3f Ohm\n',V_nom,R_int);
fprintf('Load Current: %.0f A  -->  Power = %.1f kW\n',I_load,V_nom*I_load/1000);

%% === STEP 2: Time Setup =================================================
dt    = 0.1;               % [s]
t_end = 1200;              % [s]
t     = 0:dt:t_end;
n     = length(t);

%% === STEP 3: Thermal Runaway Physics ===================================
% dT/dt = (I^2*R + A*exp(B*(T - Tcrit)) - hA*(T - Tamb)) / (m*Cp)

A_rxn = 10;                % [W]
B_rxn = 0.15;              % [1/K]
Tcrit = 150;               % [degC]
Tmax  = 500;               % [degC] safety cutoff

T     = zeros(1,n);
T(1)  = Tamb;

for k = 1:n-1
    Q_elec = (I_load^2)*R_int;                 % Joule heating [W]
    Q_rxn  = A_rxn * exp(B_rxn*(T(k)-Tcrit));  % Reaction heat [W]
    Q_cool = hA * (T(k)-Tamb);                 % Cooling [W]
    dTdt   = (Q_elec + Q_rxn - Q_cool)/(mass*Cp);
    T(k+1) = T(k) + dTdt*dt;

    % Stop if runaway reached
    if T(k+1) > Tmax
        disp(['Thermal runaway reached ', num2str(T(k)), ...
              ' degC at t = ', num2str(t(k)), ' s']);
        T(k+1:end) = NaN;
        break
    end
end

%% === STEP 4: Plot Results ==============================================
figure('Name','BMW iX5 Thermal Runaway','NumberTitle','off','Color','w');

plot(t,T,'r','LineWidth',2); grid on;
xlabel('Time [s]','FontWeight','bold');
ylabel('Temperature [degC]','FontWeight','bold');
title('Thermal Runaway Simulation of BMW iX5 Li-ion Battery Pack');
ylim([0 550]);

hold on;
yline(Tcrit,'--b','Tcrit = 150 degC','LineWidth',1.2);
yline(Tamb,'--k','Ambient = 25 degC','LineWidth',1);
legend('Temperature','Location','NorthWest');
hold off;

%% === STEP 5: Text Output ===============================================
if max(T) < Tcrit
    disp('System remained stable. No runaway.');
elseif any(isnan(T))
    disp('Runaway occurred - uncontrolled heating beyond Tcrit.');
else
    disp('System approached runaway threshold but stabilized.');
end

disp('Simulation complete.');
