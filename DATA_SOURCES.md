# Data sources

## Solar and weather: `data/pvgis_utem_2023.csv`

Hourly data for 2023 from PVGIS 5.3 (ERA5 radiation database), European Commission Joint Research Centre.

- Location: UTeM, Melaka, Malaysia (2.314 N, 102.318 E, 80 m)
- Plane: 10 degree tilt, facing south (azimuth 0)
- Reference system: 1 kWp crystalline silicon, 14% losses
- Time stamps are UTC; the model converts them to UTC+8

Source: https://re.jrc.ec.europa.eu/pvg_tools/
PVGIS data is free to reuse with credit to the European Commission Joint Research Centre.

## Building load: `data/G1_load_profile_2023.csv`

Synthetic hourly load created for this project (`src/G1_make_load_profile.m`), because the base paper's measured data was not published.

- Scaled to 421.55 kWh/day (base paper average), giving 153.9 MWh per year and a 36.05 kW peak
- Weekday and weekend shapes, monthly cooling factor, 2023 Malaysian public holidays, estimated semester breaks

## Tariff, export and emissions

- Electricity tariff from 1 July 2025: Suruhanjaya Tenaga (Energy Commission), TNB tariff schedule. https://myenergystats.st.gov.my/documents/d/guest/jadual-tarif-tnb-terkini
- Solar ATAP rules: Sustainable Energy Development Authority (SEDA) Malaysia, 2026.
- Average system marginal price, about RM 0.18/kWh (March 2026, industry source).
- Grid emission factor 0.740 kg CO2/kWh, Peninsular Malaysia 2024: Suruhanjaya Tenaga.

## Costs

- Battery: RM 1,350/kWh, middle of Malaysian retail listings (RM 1,000 to 1,500/kWh), team survey 2026.
- PV, inverter, operation and maintenance, finance: Table 3 of Hossain et al. (2023).
