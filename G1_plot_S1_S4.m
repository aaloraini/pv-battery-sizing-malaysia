%% G1_plot_S1_S4.m

clear; clc;
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'src'));
load(fullfile(here, 'data', 'G1_inputs.mat'), 'T');
load(fullfile(here, 'results', 'S1_S4_results.mat'));
figDir = fullfile(here, 'results', 'figures');

%% 1. Day comparison: weekday where our dispatch cuts the import peak the most
day = dateshift(T.Time, 'start', 'day');
[g, days] = findgroups(day);
peak1 = splitapply(@max, R1.imp, g);
peak2 = splitapply(@max, R2.imp, g);
isWD = ~ismember(weekday(days), [1 7]);
gain = (peak1 - peak2) .* isWD;
[~, k] = max(gain);
d = find(day == days(k));
f2 = figure('Color','w'); theme(f2, 'light');
plot(0:23, T.load_kW(d), '-o', 'LineWidth', 1.5); hold on;
plot(0:23, R1.Pp(d), ':', 'LineWidth', 1.5);
plot(0:23, R1.imp(d), '-', 'LineWidth', 1.5);
plot(0:23, R2.imp(d), '-', 'LineWidth', 2.2);
plot(0:23, R2.Pb(d), '--', 'LineWidth', 1.5);
yline(x2(3), ':', sprintf('S2 threshold %.1f kW', x2(3)), 'LabelHorizontalAlignment', 'left');
xlabel('Hour'); ylabel('Power (kW)'); grid on; xlim([0 23]);
legend('Load', 'PV output', 'Grid import, S1 (paper rules)', 'Grid import, S2 (our dispatch)', ...
       'Battery, S2 (+charge, -discharge)', 'Location', 'northwest');
title(sprintf('%s: paper rules against our dispatch', datestr(days(k), 'dd mmmm yyyy')));
exportgraphics(f2, fullfile(figDir, 'S1S2_day_compare.png'), 'Resolution', 200);
fprintf('Day shown: %s (S1 peak %.1f kW, S2 peak %.1f kW)\n', datestr(days(k)), peak1(k), peak2(k));

%% 2. 20-year NPC by scenario
names = {'Baseline (grid only)', 'S1 Paper design', 'S2 Optimised', 'S3 With ageing'};
v = [Eb.NPC E1.NPC E2.NPC E3.NPC] / 1e3;
f3 = figure('Color','w'); theme(f3, 'light');
b = bar(categorical(names, names), v); grid on;
ylim([900 1200]);
text(1:4, v + 8, compose('RM %.0fk', v), 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
ylabel('20-year NPC (RM thousand)'); title('20-year net present cost, 2025 MV tariff (axis starts at 900)');
exportgraphics(f3, fullfile(figDir, 'S1S3_npc.png'), 'Resolution', 200);
fprintf('Figures redrawn.\n');
