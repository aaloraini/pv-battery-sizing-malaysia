function P = G1_params_2025(category)
%G1_PARAMS_2025  Enhanced assumptions for 2025-2026 ('MV' base case or 'LV')

if nargin < 1, category = 'MV'; end
P = G1_params_base();

% ---- E1: July 2025 tariff and Solar ATAP
P.tariff = category;
switch upper(category)
    case 'MV'
        P.e2025   = 0.2983;          % energy charge, RM/kWh
        P.eCredit = 0.2983;          % part of the bill export credits can offset
        P.dem2025 = 29.43 + 59.84;   % capacity + network, RM/kW of monthly max demand
        P.ret2025 = 200;             % retail charge, RM/month
    case 'LV'
        P.e2025   = 0.2703 + 0.0883 + 0.1482;   % energy + capacity + network per kWh
        P.eCredit = 0.2703;                     % credits offset the energy charge only
        P.dem2025 = 0;
        P.ret2025 = 20;
    otherwise
        error('Category must be MV or LV');
end
P.smp    = 0.18;      % export credit, RM/kWh (average SMP)
P.Pf_max = Inf;       % no fixed export cap under Solar ATAP

% ---- E3: threshold dispatch
P.dispatch = 'smart';
P.nightEnd = 7;       % grid top-up allowed before 07:00

% ---- E2: battery ageing
P.degrade       = false;      % switched on in S3
P.calFade       = 0.02;       % capacity lost per year, calendar ageing
P.cycFadePerEFC = 0.20/4000;  % 20% lost over 4,000 equivalent full cycles
P.eolLoss       = 0.20;       % replace at 80% state of health
P.maxLife       = 15;         % years

% ---- E4: costs and emissions
P.Cb = 1350;                  % battery, RM/kWh (team price survey)
P.Rb = P.Cb * 1055/1508;      % replacement, same ratio as the base paper
P.ef_kgkWh = 0.740;           % Peninsular grid factor, 2024
end
