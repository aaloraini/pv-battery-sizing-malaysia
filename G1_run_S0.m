%% G1_run_S0.m

clear; clc;
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'src'));
load(fullfile(here, 'data', 'G1_inputs.mat'), 'T');
resDir = fullfile(here, 'results');  figDir = fullfile(resDir, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end

P = G1_params_base();

%% 1. Baseline: no PV, no battery
Rb0 = G1_simulate(T, 0, 0, P);
Eb0 = G1_economics(Rb0, Rb0, 0, 0, P);

%% 2. The paper's design: 32 kW PV, 14 kWh battery
Rp = G1_simulate(T, 32, 14, P);
Ep = G1_economics(Rp, Rb0, 32, 14, P);

%% 3. Our own optimum under the paper's rules (full grid search)
pvGrid = 0:1:floor(P.PVmax_kW);       % limited by the roof (35 kW)
ebGrid = 0:2:40;
NPC = nan(numel(ebGrid), numel(pvGrid));
fprintf('Grid search: %d designs ', numel(NPC));
for a = 1:numel(pvGrid)
    for c = 1:numel(ebGrid)
        R = G1_simulate(T, pvGrid(a), ebGrid(c), P);
        Ec = G1_economics(R, Rb0, pvGrid(a), ebGrid(c), P);
        NPC(c, a) = Ec.NPC;
    end
    if mod(a, 6) == 0, fprintf('.'); end
end
fprintf(' done\n');
[~, k] = min(NPC(:));  [c, a] = ind2sub(size(NPC), k);
pvOpt = pvGrid(a);  ebOpt = ebGrid(c);
Ro = G1_simulate(T, pvOpt, ebOpt, P);
Eo = G1_economics(Ro, Rb0, pvOpt, ebOpt, P);

%% 4. Summary table
names = {'Baseline (grid only)'; 'Paper design 32 kW / 14 kWh'; ...
         sprintf('Our optimum %d kW / %d kWh', pvOpt, ebOpt)};
RR = {Rb0, Rp, Ro};  EE = {Eb0, Ep, Eo};
row = @(R,E) [R.E_pv/1e3, R.E_imp/1e3, R.E_exp/1e3, R.E_dump/1e3, max(R.MD), ...
              E.capex, E.NPC, E.COE, E.SPBP, 100*E.ROI, E.CO2_t, 100*E.CO2cut, ...
              100*E.energyCut, 100*E.peakCut];
M = cell2mat(cellfun(row, RR', EE', 'UniformOutput', false));
S = array2table(M, 'RowNames', names, 'VariableNames', ...
    {'PV_MWh','Import_MWh','Export_MWh','Dump_MWh','PeakImport_kW', ...
     'Capex_RM','NPC_RM','COE_RMkWh','Payback_yr','ROI_pct','CO2_t', ...
     'CO2cut_pct','ImportCut_pct','PeakCut_pct'});
S.Payback_yr(1) = NaN;  S.ROI_pct(1) = NaN;
disp(S);
writetable(S, fullfile(resDir, 'S0_summary.csv'), 'WriteRowNames', true);

fprintf('\n--- Validation against the base paper ---\n');
fprintf('Baseline grid CO2      : %6.1f t   (paper 83.19 t)\n', Eb0.CO2_t);
fprintf('Optimal PV             : %6d kW  (paper 32 kW)\n', pvOpt);
fprintf('Optimal battery        : %6d kWh (paper 14 kWh)\n', ebOpt);
fprintf('Peak demand cut, 32/14 : %6.2f %%  (paper 5.85 %%)\n', 100*Ep.peakCut);
fprintf('Import cut, 32/14      : %6.2f %%  (paper 13.71 %%)\n', 100*Ep.energyCut);
fprintf('PV specific yield      : %6.0f kWh/kWp (paper 4.9 kWh/kWp/day = 1,789)\n', Rp.E_pv/32);

save(fullfile(resDir, 'S0_results.mat'), 'P', 'Rb0', 'Eb0', 'Rp', 'Ep', 'Ro', 'Eo', ...
     'pvGrid', 'ebGrid', 'NPC', 'S');

%% 5. Figures
% (a) NPC map
f1 = figure('Color','w'); theme(f1, 'light');
contourf(pvGrid, ebGrid, NPC/1e3, 20, 'LineColor', 'none'); colorbar; hold on;
h1 = plot(32, 14, 'kx', 'MarkerSize', 12, 'LineWidth', 2);
h2 = plot(pvOpt, ebOpt, 'o', 'MarkerSize', 11, 'LineWidth', 2, 'MarkerEdgeColor', 'w', 'MarkerFaceColor', [0.85 0.1 0.1]);
xlabel('PV capacity (kW)'); ylabel('Battery capacity (kWh)');
title('S0: 20-year NPC (RM thousand), C1 tariff');
legend([h1 h2], {'Paper design', 'Our optimum'}, 'Location', 'northeast');
exportgraphics(f1, fullfile(figDir, 'S0_npc_map.png'), 'Resolution', 200);

% (b) One weekday: power flows for the paper's design
d = find(T.Time >= datetime(2023,3,8) & T.Time < datetime(2023,3,9));
f2 = figure('Color','w'); theme(f2, 'light');
plot(0:23, T.load_kW(d), '-o', 'LineWidth', 1.5); hold on;
plot(0:23, Rp.Pp(d), '-s', 'LineWidth', 1.5);
plot(0:23, Rp.imp(d), '-', 'LineWidth', 1.5);
plot(0:23, Rp.Pb(d), '--', 'LineWidth', 1.5);
yline(P.Pd_lim, ':', 'Demand limit');
xlabel('Hour'); ylabel('Power (kW)'); grid on; xlim([0 23]);
legend('Load', 'PV', 'Grid import', 'Battery (+charge)', 'Location', 'northwest');
title('S0: 8 March 2023, 32 kW PV / 14 kWh battery');
exportgraphics(f2, fullfile(figDir, 'S0_day_flows.png'), 'Resolution', 200);

fprintf('\nSaved results/S0_summary.csv, S0_results.mat and figures\n');
