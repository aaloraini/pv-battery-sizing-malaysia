function Ec = G1_economics(R, Rbase, Ppv_kW, Eb_kWh, P)
%G1_ECONOMICS  NPC, COE, payback, ROI and CO2 for one design

af  = @(r, N) ((1+r)^N - 1) / (r*(1+r)^N);
i = P.i;  N = P.N;
q = (i - P.esc) / (1 + P.esc);
Nin = P.invPerPV * Ppv_kW;

% Battery replacement years
Ec.batLife = P.repYear;  Ec.EFC = 0;
if Eb_kWh > 0
    Ec.EFC = R.E_dis / Eb_kWh;                       % equivalent full cycles per year
    if P.degrade
        fade = P.calFade + Ec.EFC * P.cycFadePerEFC;  % capacity lost per year
        Ec.batLife = min(P.eolLoss / fade, P.maxLife);
    end
end
repYears = Ec.batLife : Ec.batLife : N - 1e-9;
batRepPW = sum(1 ./ (1+i).^repYears);

salv = P.Cpv * (P.PVlife - N) / P.PVlife;
NPCpv  = Ppv_kW * (P.Cpv + P.OMpv*af(i,N) - salv);
NPCb   = Eb_kWh * (P.Cb  + P.OMb*af(i,N) + P.Rb*batRepPW);
NPCin  = Nin    * (P.Cin + P.Rin/(1+i)^P.repYear);
NPCsys = NPCpv + NPCb + NPCin;
NPCel  = R.Cel * af(q,N);

Ec.nBatRep = numel(repYears);
Ec.NPCsys = NPCsys;  Ec.NPCel = NPCel;  Ec.NPC = NPCsys + NPCel;
Ec.COE    = (NPCsys/af(i,N) + NPCel/af(q,N)) / R.E_load;
Ec.capex  = Ppv_kW*P.Cpv + Eb_kWh*P.Cb + Nin*P.Cin;
Ec.annualSaving = Rbase.Cel - R.Cel;
Ec.SPBP   = NPCsys / max(Ec.annualSaving, eps);
Ec.ROI    = (N*Ec.annualSaving - NPCsys) / max(NPCsys, eps);
Ec.CO2_t  = R.E_imp * P.ef_kgkWh / 1000;
Ec.CO2cut = 1 - Ec.CO2_t / (Rbase.E_imp * P.ef_kgkWh / 1000);
Ec.peakCut   = 1 - max(R.MD) / max(Rbase.MD);
Ec.mdSumCut  = 1 - sum(R.MD) / sum(Rbase.MD);
Ec.energyCut = 1 - R.E_imp / Rbase.E_imp;
end
