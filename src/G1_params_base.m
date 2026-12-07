function P = G1_params_base()
%G1_PARAMS_BASE  Base paper assumptions (Hossain et al., 2023)

% ---- PV (Eq. 2)
P.eta_p     = 0.90;     % assumed, converter + cable efficiency
P.kT        = 0.004;    % temperature derating per degC
P.roof_m2   = 350.25;   % usable rooftop
P.m2_per_kW = 10;       % assumed, roof area per kW incl. spacing
P.PVmax_kW  = P.roof_m2 / P.m2_per_kW;

% ---- Battery
P.socMin    = 0.20;
P.socMax    = 1.00;
P.eta_ch    = 0.95;     % charging efficiency
P.eta_dis   = 0.98;     % discharging efficiency
P.sigma_h   = 0.01/24;  % assumed, self-discharge 1% per day
P.rule1     = 'paper';  % 'paper' = discharge Pl-Pp, 'shave' = Pl-Pp-Pdlim

% ---- Grid limits
P.Pd_lim    = 18;       % demand limit (kW)
P.Pf_max    = 10;       % max PV export (kW)

% ---- Tariff: TNB C1 (Eq. 17)
P.tariff    = 'C1';
P.e_RMkWh   = 0.365;    % energy charge
P.md_RMkW   = 30.30;    % maximum demand charge, per month
P.fit_RMkWh = 0.4486;   % FiT export rate

% ---- Costs (Table 3)
P.Cpv   = 1450;  P.OMpv = 75;   P.PVlife = 25;   % RM/kW, RM/kW/yr, years
P.Cb    = 1508;  P.OMb  = 30;   P.Rb     = 1055; % RM/kWh, RM/kWh/yr, replacement
P.Cin   = 2000;  P.Rin  = 950;                   % RM/kW, replacement
P.invPerPV = 1.0;    % assumed, inverter kW = PV kW
P.repYear  = 10;     % battery and inverter replaced after 10 years

% ---- Finance
P.i     = 0.06;      % interest rate
P.esc   = 0.02;      % electricity escalation
P.N     = 20;        % project life (years)

% ---- Defaults for later scenarios (off in S0)
P.dispatch  = 'paper';  % 'paper' = five rules, 'smart' = threshold dispatch
P.capFactor = 1.0;      % usable share of battery capacity
P.degrade   = false;    % battery ageing
P.afa       = 0;        % fuel adjustment surcharge (RM/kWh)

% ---- Emissions
P.ef_kgkWh = 0.540;  % grid emission factor used in the base paper baseline
end
