%% G1_build_inputs.m

clear; clc;
here    = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'src'));
dataDir = fullfile(here, 'data');
figDir  = fullfile(here, 'results', 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end

yr = 2023;
dailyKWh = 421.55;                      % base paper, FKE-2 building

%% 1. Load
L = G1_make_load_profile(dailyKWh, yr);
writetimetable(L, fullfile(dataDir, 'G1_load_profile_2023.csv'));

%% 2. Solar
S = G1_read_pvgis(fullfile(dataDir, 'pvgis_utem_2023.csv'), yr);
if height(S) ~= height(L)
    error('Solar has %d hours but load has %d.', height(S), height(L));
end

%% 3. Combine and save
T = L;
T.G_poa     = S.G_poa;
T.T_air     = S.T_air;
T.WS        = S.WS;
T.P_1kWp_W  = S.P_1kWp_W;
save(fullfile(dataDir, 'G1_inputs.mat'), 'T');

%% 4. Summary for the report
fprintf('\n--- Input summary, %d ---\n', yr);
fprintf('Annual load          : %8.1f MWh\n', sum(T.load_kW)/1000);
fprintf('Average daily load   : %8.2f kWh/day\n', sum(T.load_kW)/365);
fprintf('Peak load            : %8.2f kW\n', max(T.load_kW));
fprintf('Plane irradiation    : %8.0f kWh/m2/yr\n', sum(T.G_poa)/1000);
fprintf('PVGIS specific yield : %8.0f kWh/kWp/yr\n', sum(T.P_1kWp_W,'omitnan')/1000);
fprintf('Mean air temperature : %8.1f degC\n', mean(T.T_air));

%% 5. Figures
hr = hour(T.Time);
isWD = ~any(weekday(T.Time) == [1 7], 2);

% (a) Average weekday and weekend load by hour
f1 = figure('Color','w'); theme(gcf, 'light');
plot(0:23, accumarray(hr(isWD)+1,  T.load_kW(isWD),  [], @mean), '-o', 'LineWidth', 1.5); hold on;
plot(0:23, accumarray(hr(~isWD)+1, T.load_kW(~isWD), [], @mean), '-s', 'LineWidth', 1.5);
xlabel('Hour of day'); ylabel('Load (kW)'); xlim([0 23]); grid on;
legend('Weekday','Weekend','Location','northwest');
title('Average daily load profile');
exportgraphics(f1, fullfile(figDir, 'fig_load_daily_profile.png'), 'Resolution', 200);

% (b) Daily energy over the year
dayE = retime(T(:,'load_kW'), 'daily', 'sum');
f2 = figure('Color','w'); theme(gcf, 'light');
plot(dayE.Time, dayE.load_kW, 'LineWidth', 1); grid on;
ylabel('Daily load (kWh)'); title('Daily load energy, 2023');
exportgraphics(f2, fullfile(figDir, 'fig_load_daily_energy.png'), 'Resolution', 200);

% (c) Monthly solar irradiation on the panel plane
monG = retime(T(:,'G_poa'), 'monthly', 'sum');
f3 = figure('Color','w'); theme(gcf, 'light');
bar(1:12, monG.G_poa/1000); grid on;
xticks(1:12); xticklabels({'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'});
ylabel('Irradiation (kWh/m^2)'); title('Monthly plane-of-array irradiation, UTeM Melaka');
exportgraphics(f3, fullfile(figDir, 'fig_solar_monthly.png'), 'Resolution', 200);

% (d) One week: load against 32 kW of PV (base paper size), PVGIS output
wkIdx = T.Time >= datetime(yr,3,6) & T.Time < datetime(yr,3,13);
f4 = figure('Color','w'); theme(gcf, 'light');
plot(T.Time(wkIdx), T.load_kW(wkIdx), 'LineWidth', 1.5); hold on;
plot(T.Time(wkIdx), 32*T.P_1kWp_W(wkIdx)/1000, 'LineWidth', 1.5); grid on;
ylabel('Power (kW)'); legend('Load','PV output, 32 kWp');
title('Sample week (6-12 March): load and PV');
exportgraphics(f4, fullfile(figDir, 'fig_week_load_vs_pv.png'), 'Resolution', 200);

fprintf('\nSaved data/G1_inputs.mat and figures in results/figures\n');
