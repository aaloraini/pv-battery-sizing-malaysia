%% G1_run_S1_S4.m

clear; clc;
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'src'));
load(fullfile(here, 'data', 'G1_inputs.mat'), 'T');
resDir = fullfile(here, 'results');  figDir = fullfile(resDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end

lb = [0 0 15];  ub = [35 60 36];        % PV (kW), battery (kWh), threshold (kW)
nP = 15;  nIt = 25;                     % 390 simulations per PSO run

%% 1. Baseline under the 2025 MV tariff
P = G1_params_2025('MV');
Rb = G1_simulate(T, 0, 0, P);
Eb = G1_economics(Rb, Rb, 0, 0, P);

%% 2. S1: paper design, paper rules, new tariff
P1 = P;  P1.dispatch = 'paper';  P1.Pf_max = 10;     % paper rules and export cap, today's prices
R1 = G1_simulate(T, 32, 14, P1);
E1 = G1_economics(R1, Rb, 32, 14, P1);

%% 3. S2: PSO, our dispatch, no ageing
fprintf('S2 PSO ');
[x2, ~, h2] = G1_pso(@(x) npcOf(T, x, P, Rb), lb, ub, nP, nIt, 1);
[R2, E2] = runDesign(T, x2, P, Rb);

%% 4. S3: PSO with battery ageing
P3 = P;  P3.degrade = true;  P3.capFactor = 0.90;   % average state of health over life
fprintf('S3 PSO ');
[x3, ~, h3] = G1_pso(@(x) npcOf(T, x, P3, Rb), lb, ub, nP, nIt, 1);
[R3, E3] = runDesign(T, x3, P3, Rb);

%% 5. Summary table
names = {'Baseline (grid only)'; 'S1 Paper design, 2025 tariff'; ...
         'S2 Optimised, our dispatch'; 'S3 S2 + battery ageing'};
X  = [0 0 NaN; 32 14 NaN; x2; x3];
RR = {Rb, R1, R2, R3};  EE = {Eb, E1, E2, E3};
M = zeros(4, 15);
for k = 1:4
    R = RR{k}; E = EE{k};
    M(k,:) = [X(k,1), X(k,2), X(k,3), R.E_pv/1e3, R.E_imp/1e3, R.E_exp/1e3, ...
              max(R.MD), sum(R.MD), R.Cel, E.capex, E.NPC, E.COE, E.SPBP, E.CO2_t, E.batLife];
end
S = array2table(M, 'RowNames', names, 'VariableNames', ...
    {'PV_kW','Battery_kWh','Threshold_kW','PV_MWh','Import_MWh','Export_MWh', ...
     'PeakImport_kW','SumMonthlyMD_kW','AnnualBill_RM','Capex_RM','NPC_RM', ...
     'COE_RMkWh','Payback_yr','CO2_t','BatteryLife_yr'});
S.Payback_yr(1) = NaN;  S.BatteryLife_yr([1 2]) = [NaN; 10];
disp(S);
writetable(S, fullfile(resDir, 'S1_S4_summary.csv'), 'WriteRowNames', true);

%% 6. S4: sensitivity on S3 (re-optimised each time)
cases = {'Base (S3)',            @(p) p;
         'Battery price -30%',   @(p) setf(p, 'Cb', p.Cb*0.7, 'Rb', p.Rb*0.7);
         'Battery price +30%',   @(p) setf(p, 'Cb', p.Cb*1.3, 'Rb', p.Rb*1.3);
         'Export rate -30%',     @(p) setf(p, 'smp', p.smp*0.7);
         'Export rate +30%',     @(p) setf(p, 'smp', p.smp*1.3);
         'Fuel surcharge +3.79 sen/kWh', @(p) setf(p, 'afa', 0.0379);
         'LV tariff (no demand charge)', @(p) lvOf(p)};
nC = size(cases, 1);  Sx = zeros(nC, 7);
for c = 1:nC
    Pc = cases{c,2}(P3);
    Rbc = G1_simulate(T, 0, 0, Pc);
    if c == 1
        xc = x3;
    else
        fprintf('S4 %-30s', cases{c,1});
        xc = G1_pso(@(x) npcOf(T, x, Pc, Rbc), lb, ub, nP, nIt, 1);
    end
    [Rc, Ecc] = runDesign(T, xc, Pc, Rbc);
    Sx(c,:) = [xc, Ecc.NPC, Ecc.COE, Ecc.SPBP, Rc.Cel];
end
S4 = array2table(Sx, 'RowNames', cases(:,1), 'VariableNames', ...
    {'PV_kW','Battery_kWh','Threshold_kW','NPC_RM','COE_RMkWh','Payback_yr','AnnualBill_RM'});
disp(S4);
writetable(S4, fullfile(resDir, 'S4_sensitivity.csv'), 'WriteRowNames', true);

save(fullfile(resDir, 'S1_S4_results.mat'), 'P', 'P3', 'Rb', 'Eb', 'R1', 'E1', ...
     'x2', 'R2', 'E2', 'x3', 'R3', 'E3', 'S', 'S4', 'h2', 'h3');

%% 7. Figures
% (a) Monthly maximum demand
f1 = figure('Color','w'); theme(f1, 'light');
bar(1:12, [Rb.MD R1.MD R2.MD R3.MD]); grid on;
xticks(1:12); xticklabels({'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'});
ylabel('Monthly maximum demand (kW)');
legend('Baseline', 'S1 paper design', 'S2 optimised', 'S3 with ageing', 'Location', 'southoutside', 'Orientation', 'horizontal');
title('Monthly maximum demand by scenario');
exportgraphics(f1, fullfile(figDir, 'S1S3_monthly_md.png'), 'Resolution', 200);

% (b) and (c) are drawn by G1_plot_S1_S4 (called below)

% (d) PSO convergence
f4 = figure('Color','w'); theme(f4, 'light');
plot(1:nIt, h2/1e3, '-o', 1:nIt, h3/1e3, '-s', 'LineWidth', 1.5); grid on;
xlabel('Iteration'); ylabel('Best NPC (RM thousand)');
legend('S2', 'S3'); title('PSO convergence');
exportgraphics(f4, fullfile(figDir, 'S2S3_pso_convergence.png'), 'Resolution', 200);

fprintf('\nSaved results/S1_S4_summary.csv, S4_sensitivity.csv, S1_S4_results.mat\n');
G1_plot_S1_S4;   % day comparison and NPC figures

%% Local functions
function c = npcOf(T, x, P, Rb)
    R = G1_simulate(T, x(1), x(2), P, x(3));
    E = G1_economics(R, Rb, x(1), x(2), P);
    c = E.NPC;
end
function [R, E] = runDesign(T, x, P, Rb)
    R = G1_simulate(T, x(1), x(2), P, x(3));
    E = G1_economics(R, Rb, x(1), x(2), P);
end
function p = setf(p, varargin)
    for k = 1:2:numel(varargin), p.(varargin{k}) = varargin{k+1}; end
end
function p = lvOf(p)
    q = G1_params_2025('LV');
    for f = {'tariff','e2025','eCredit','dem2025','ret2025'}, p.(f{1}) = q.(f{1}); end
end
