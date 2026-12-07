# Techno-Economic Optimisation of Solar PV and Battery Energy Storage Systems

MATLAB model for sizing rooftop PV and battery storage for a grid-connected Malaysian university building, under the July 2025 electricity tariff and the Solar ATAP export scheme.

It reproduces and extends Hossain et al. (2023), who sized a PV and battery system for the FKE-2 building at UTeM, Melaka, under the old C1 tariff.

Group 1 project for BEX3013 Engineers in Society, UCSI University, September 2026.

## What the model does

- Simulates one year in hourly steps (8,760 hours): PV output, battery state of charge, grid import and export.
- Calculates the monthly electricity bill, 20-year net present cost (NPC), cost of electricity, payback and CO2.
- Optimises PV size, battery size and the battery dispatch threshold together with particle swarm optimisation (PSO).

Four enhancements over the base paper:

| | Enhancement | Base paper | This model |
|---|---|---|---|
| E1 | Tariff and export | C1 tariff, FiT export | July 2025 MV tariff, Solar ATAP export at average SMP |
| E2 | Battery ageing | Replaced at 10 years, no capacity loss | Calendar and cycle fade, replaced at 80% state of health |
| E3 | Dispatch | Five fixed rules | Threshold dispatch, threshold optimised with the sizes |
| E4 | Emissions and prices | Two different CO2 factors, 2023 battery price | One factor (0.740 kg/kWh), 2026 battery price |

## Results

| Scenario | PV (kW) | Battery (kWh) | Annual bill (RM) | 20-year NPC (RM) | Payback (yr) | CO2 (t/yr) |
|---|---|---|---|---|---|---|
| Baseline, grid only | 0 | 0 | 84,491 | 1,156,300 | | 113.9 |
| S1: paper design, 2025 tariff | 32 | 14 | 65,716 | 1,076,100 | 9.4 | 79.1 |
| S2: optimised | 35 | 6.6 | 61,705 | 1,018,500 | 7.6 | 76.2 |
| S3: optimised, with ageing | 35 | 6.9 | 61,778 | 1,022,400 | 7.8 | 76.2 |

Under the 2025 tariff the optimised design costs RM 53,700 (5.0%) less over 20 years than the base paper's design, with ageing included. Full tables are in `results/`.

## How to run

Requires MATLAB R2025a or later (the figures use `theme`); tested on R2026b. No toolboxes are needed.

1. `G1_build_inputs`: builds the hourly dataset (`data/G1_inputs.mat`) and the input figures.
2. `G1_run_S0`: reproduces the base paper under the C1 tariff (grid search, about 1 minute).
3. `G1_run_S1_S4`: runs scenarios S1 to S4 with PSO (about 5 to 10 minutes) and draws all result figures.

`G1_plot_S1_S4` redraws the S1 to S4 figures from saved results without re-optimising.

## Folder structure

```
G1_build_inputs.m      build the input dataset
G1_run_S0.m            scenario S0, reproduce the base paper
G1_run_S1_S4.m         scenarios S1 to S4
G1_plot_S1_S4.m        redraw S1 to S4 figures
src/                   model functions (simulation, economics, PSO, parameters, data readers)
data/                  PVGIS solar data and synthetic load profile, 2023
results/               result tables (CSV) and figures (PNG)
```

## Data sources

See [DATA_SOURCES.md](DATA_SOURCES.md).

## Team

- Aloraini Abdulhakim
- Ahmed Sadman Tahmid
- Salma Yasser Abdelsamie

Lecturer: Asst. Prof. Ir. Dr. Tiang Sew Sun, Department of Electrical and Electronic Engineering, UCSI University.

## Citation

If you use this model, please cite:

> Aloraini, A., Tahmid, A. S., & Abdelsamie, S. Y. (2026). *Techno-economic optimisation of solar PV and battery energy storage systems* [Computer software]. Retrieved from https://github.com/aaloraini/pv-battery-sizing-malaysia

and the base paper:

> Hossain, J., Kadir, A. F. A., Shareef, H., Manojkumar, R., Saeed, N., & Hanafi, A. N. (2023). A grid-connected optimal hybrid PV-BES system sizing for Malaysian commercial buildings. *Sustainability, 15*(13), 10564. https://doi.org/10.3390/su151310564

## Licence

Code: MIT (see `LICENSE`). Data: see `DATA_SOURCES.md`.
