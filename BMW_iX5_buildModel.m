%% Clean BMW iX5 Battery Simulation – Compatible with all MATLAB versions
% ------------------------------------------------------------------------
clc; clear; close all;

% ---------------- Parameters ----------------
V_nom = 400;              % Nominal voltage [V]
E_usable = 105.2e3;       % Wh
C_nom = E_usable / V_nom; % Ah
R_int = 0.005;            % Internal resistance [ohm]
I_load = 300;             % Constant current [A]
simTime = 600;            % seconds

% Derived quantities
Power = V_nom * I_load / 1000; % kW

fprintf('Running simple BMW iX5 Battery simulation...\n');
fprintf('Nominal Voltage = %.0f V | Load Current = %.0f A | Power = %.1f kW\n',...
        V_nom, I_load, Power);

% ---------------- Simulation Logic ----------------
dt = 1;                         % time step [s]
time = 0:dt:simTime;             % time vector
SOC0 = 1.0;                      % initial SOC
Cap_As = C_nom * 3600;           % capacity in As
SOC = SOC0 - (I_load * time) / Cap_As; % linear SOC decay
SOC(SOC < 0) = 0;

% Voltage model (simple linear drop)
Vocv = V_nom .* (0.9 + 0.1*SOC);          % open-circuit voltage
Vterm = Vocv - I_load * R_int;            % terminal voltage
Vterm(Vterm < 0) = 0;

% Temperature model (basic Joule heating)
mass = 600;                    % kg battery pack
Cp = 900;                      % J/kg·K
Tamb = 25;                     % °C
Qdot = (I_load.^2) * R_int;    % heat generation [W]
Temp = Tamb + (Qdot .* time) / (mass * Cp);

% ---------------- Results ----------------
figure('Name','BMW iX5 Battery Simulation','NumberTitle','off');

subplot(3,1,1)
plot(time,SOC*100,'LineWidth',1.6)
grid on; ylabel('SOC [%]'); title('BMW iX5 Battery – Simple Simulation')

subplot(3,1,2)
plot(time,Vterm,'r','LineWidth',1.6)
grid on; ylabel('Voltage [V]')

subplot(3,1,3)
plot(time,Temp,'k','LineWidth',1.6)
grid on; ylabel('Temperature [°C]'); xlabel('Time [s]')

fprintf('✅ Simulation completed successfully.\n');
