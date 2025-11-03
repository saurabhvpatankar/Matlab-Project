%% Initialization script: BMW iX5 Battery System (R2025b)
% --------------------------------------------------------
clear; clc;

% -------- Electrical parameters --------
V_nom      = 400;           % [V] Nominal system voltage
E_usable   = 105.2e3;       % [Wh] Usable energy
C_nom      = E_usable / V_nom; % [Ah] Nominal capacity
N_series   = 108;           % series cells
N_parallel = 3;             % parallel strings
R_int_cell = 1.5e-3;        % [ohm]
R_pack     = R_int_cell / N_parallel; % [ohm] pack equivalent

% -------- Thermal parameters --------
T_amb  = 25;                % [°C]
h_conv = 50;                % [W/m²-K]
C_th   = 800;               % [J/kg-K]
m_cell = 0.8;               % [kg]
A_cell = 0.02;              % [m²]
T_init = T_amb;

% -------- Lookup tables --------
SOC_vec = [0 0.1 0.2 0.4 0.6 0.8 1.0];
OCV_vec = [3.0 3.4 3.6 3.8 3.95 4.1 4.2];      % [V]
R_vec   = R_pack * [1.4 1.2 1.1 1.0 1.0 1.1 1.3];  % ✅ Fixed variable name

% Export to base workspace
vars = who;
for i = 1:numel(vars)
    assignin('base',vars{i},eval(vars{i}));
end
disp('✅ Battery parameters loaded into workspace.');
