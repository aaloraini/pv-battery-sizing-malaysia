function R = G1_simulate(T, Ppv_kW, Eb_kWh, P, Pth)
%G1_SIMULATE  One-year hourly simulation of a grid-connected PV and battery system

if nargin < 5, Pth = Inf; end
Pl = T.load_kW;  n = numel(Pl);  hr = hour(T.Time);
Pp = max(P.eta_p * Ppv_kW * (T.G_poa/1000) .* (1 - P.kT*(T.T_air - 25)), 0);   % Eq. 2

Ecap = Eb_kWh * P.capFactor;       % usable capacity
E = Ecap * P.socMax;
imp = zeros(n,1); exp_ = zeros(n,1); dump = zeros(n,1);
Pb = zeros(n,1); SOC = zeros(n,1); Edis = 0;
paper = strcmp(P.dispatch, 'paper');
shave = strcmp(P.rule1, 'shave');

for t = 1:n
    pl = Pl(t); pv = Pp(t); b = 0;          % b > 0 charge, b < 0 discharge
    if paper
        if pl >= P.Pd_lim && pv <= pl - P.Pd_lim               % Rule 1
            if shave, b = -(pl - pv - P.Pd_lim); else, b = -(pl - pv); end
        elseif pv > pl && (pv - pl) > P.Pf_max                 % Rule 2
            b = pv - pl - P.Pf_max;
        elseif pv > pl                                         % Rule 3
            b = pv - pl;
        elseif pl < P.Pd_lim && pv == 0                        % Rule 4
            b = P.Pd_lim - pl;
        elseif pl < P.Pd_lim && pv > 0                         % Rule 5
            b = P.Pd_lim - (pl - pv);
        end
    else
        net = pl - pv;
        if net < 0
            b = -net;                      % store PV surplus
        elseif net > Pth
            b = -(net - Pth);              % shave the import peak down to Pth
        elseif hr(t) < P.nightEnd
            b = Pth - net;                 % night top-up, import stays <= Pth
        end
    end
    % Battery limits (Eqs. 5, 6)
    if Ecap > 0
        if b > 0
            b = min(b, (Ecap*P.socMax - E) / P.eta_ch);
        else
            b = -min(-b, (E - Ecap*P.socMin) * P.eta_dis);
        end
    else
        b = 0;
    end
    if b > 0, E = E + P.eta_ch*b; else, E = E + b/P.eta_dis; Edis = Edis - b; end
    E = E * (1 - P.sigma_h);
    % Grid balance, export limit, dumped power
    g = pl - pv + b;
    if g >= 0
        imp(t) = g;
    else
        exp_(t) = min(-g, P.Pf_max);
        dump(t) = -g - exp_(t);
    end
    Pb(t) = b;
    if Ecap > 0, SOC(t) = E / Ecap; end
end

m = month(T.Time);
MD   = accumarray(m, imp,  [12 1], @max);   % monthly maximum demand
impM = accumarray(m, imp,  [12 1]);
expM = accumarray(m, exp_, [12 1]);

switch P.tariff
    case 'C1'          % base paper, Eq. 17
        Cel = sum(imp)*P.e_RMkWh + sum(MD)*P.md_RMkW - sum(exp_)*P.fit_RMkWh;
    otherwise          % July 2025 tariff, Solar ATAP credits
        energy = impM * (P.e2025 + P.afa);
        credit = min(expM * P.smp, impM * P.eCredit);   % no carry-forward
        Cel = sum(energy - credit + MD*P.dem2025 + P.ret2025);
end

R.Pp = Pp; R.imp = imp; R.exp = exp_; R.dump = dump; R.Pb = Pb; R.SOC = SOC;
R.MD = MD; R.Pth = Pth;
R.E_pv   = sum(Pp);   R.E_imp = sum(imp);   R.E_exp = sum(exp_);
R.E_dump = sum(dump); R.E_load = sum(Pl);   R.E_dis = Edis;
R.selfUse = (R.E_pv - R.E_exp - R.E_dump) / max(R.E_pv, eps);
R.Cel = Cel;
end
