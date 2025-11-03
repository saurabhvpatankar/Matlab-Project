%% ========================================================================
%  BMW iX5 Multi-Cell Thermal Runaway Propagation Simulation
%  Author: Saurabh Patankar
%  ------------------------------------------------------------------------
%  5x5 battery module model where one cell goes into runaway and spreads
%  heat via conduction to neighboring cells.
%  Each cell follows energy balance:
%  dT/dt = (Qgen + Qcond_in - Qcond_out - Qcool) / (m*Cp)
% ========================================================================

clc; clear; close all;

%% === STEP 1: Module Parameters =========================================
Nrow = 5;                   % number of cell rows
Ncol = 5;                   % number of cell columns
Ncell = Nrow * Ncol;

mass = 0.8;                 % [kg] per cell
Cp   = 900;                 % [J/kg*K]
Tamb = 25;                  % [degC] ambient
Tcrit = 150;                % [degC] runaway onset
Tmax  = 600;                % [degC] safety stop

R0    = 0.0045;             % [ohm] internal resistance
I_cell = 200;               % [A] discharge current per cell
alpha = 0.007;              % [1/degC] resistance coefficient

% conduction between cells (simplified thermal coupling)
k_cond = 1.2;               % [W/degC] effective conductance between neighbors
hA_surf = 15;               % [W/degC] cooling per boundary cell

% reaction parameters
A_rxn = 10;                 % [W]
B_rxn = 0.25;               % [1/K]

%% === STEP 2: Time Setup ================================================
dt = 0.2;                   % [s]
t_end = 1200;               % [s]
t = 0:dt:t_end;
n = length(t);

%% === STEP 3: Initialize Temperature Grid ===============================
T = Tamb * ones(Nrow, Ncol);
T_hist = zeros(Nrow, Ncol, n);
T_hist(:,:,1) = T;

% trigger runaway in one corner cell (hot spot)
T(3,3) = 160;  % initial runaway seed

%% === STEP 4: Simulation Loop ===========================================
for k = 1:n-1
    Tnew = T;
    for i = 1:Nrow
        for j = 1:Ncol
            % local Joule heat
            R_int = R0 * (1 + alpha*(T(i,j)-25));
            Q_elec = (I_cell^2)*R_int;

            % exothermic runaway heat if T > Tcrit
            if T(i,j) > Tcrit
                Q_rxn = A_rxn * exp(B_rxn*(T(i,j)-Tcrit));
            else
                Q_rxn = 0;
            end

            % cooling loss for boundary cells
            Q_cool = 0;
            if i==1 || i==Nrow || j==1 || j==Ncol
                Q_cool = hA_surf * (T(i,j)-Tamb);
            end

            % conductive heat exchange with 4-neighbors
            Q_cond = 0;
            if i > 1
                Q_cond = Q_cond + k_cond * (T(i-1,j)-T(i,j));
            end
            if i < Nrow
                Q_cond = Q_cond + k_cond * (T(i+1,j)-T(i,j));
            end
            if j > 1
                Q_cond = Q_cond + k_cond * (T(i,j-1)-T(i,j));
            end
            if j < Ncol
                Q_cond = Q_cond + k_cond * (T(i,j+1)-T(i,j));
            end

            % total net heat rate
            dTdt = (Q_elec + Q_rxn + Q_cond - Q_cool) / (mass*Cp);
            Tnew(i,j) = T(i,j) + dTdt*dt;

            % limit runaway
            if Tnew(i,j) > Tmax
                Tnew(i,j) = NaN;
            end
        end
    end
    T = Tnew;
    T_hist(:,:,k+1) = T;

    % break if complete runaway
    if all(isnan(T(:)))
        disp(['All cells failed at t = ', num2str(t(k)), ' s']);
        break
    end
end

%% === STEP 5: Visualization =============================================
figure('Name','Thermal Runaway Propagation','NumberTitle','off','Color','w');

for k = 1:50:n
    imagesc(T_hist(:,:,k), [20 600]);
    axis equal tight;
    colorbar;
    title(['Time = ', num2str(t(k)), ' s']);
    xlabel('Column'); ylabel('Row');
    drawnow;
end

%% === STEP 6: Summary Plot (Max Temperature) ============================
Tmax_overall = squeeze(max(max(T_hist,[],1),[],2));
figure('Name','Overall Temperature Evolution','NumberTitle','off','Color','w');
plot(t, Tmax_overall, 'r', 'LineWidth', 2);
grid on;
xlabel('Time [s]');
ylabel('Max Cell Temperature [degC]');
title('Thermal Runaway Propagation in 5x5 Battery Module');
