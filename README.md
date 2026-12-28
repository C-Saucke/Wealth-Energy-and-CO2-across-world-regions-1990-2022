# Wealth, Energy and CO2 across World Regions (1990–2022)

How are wealth, energy use and CO2 emissions related, and what drives emissions in each world region? This project combines six Our World in Data datasets in a relational SQLite database and analyses them with SQL and Python.

**Main findings (1990–2022):**

- **Growing wealth is the strongest driver of CO2 emissions in five of six regions.** In Asia, GDP per capita and emissions both more than tripled.
- **Europe is the only region that emits less than in 1990 (-36 %).** It uses 57 % less energy per unit of GDP and emits 23 % less CO2 per unit of energy, which more than offset its economic growth.
- **Cleaner energy alone was not enough.** CO2 per kWh fell in five of six regions, but total emissions fell only in Europe.

*Individual university project in "IT and Data Science", graded 1.0 (best possible grade in Germany). The grade refers to the submitted version. Afterwards, the data preparation was corrected (see [Data quality](#data-quality-corrections-after-submission)) and the energy analysis (results 3 and 4) was added.*

**Tools:** SQL (SQLite) · Python (pandas, seaborn, scikit-learn) · Jupyter Notebooks

## Key results

### 1. Asia emits the most in total, Oceania and North America the most per person

In 2022, the Asian countries in the dataset emitted 22.2 billion t of CO2, more than all other regions combined. Per person the order changes: Oceania and North America lead, and Africa stays at about 1 t.

![CO2 emissions by region in 2022](figures/co2_by_region_2022.png)

![CO2 per capita by region, 1990 to 2022](figures/co2_per_capita_1990_2022.png)

### 2. Richer regions emit more, but not every region follows the same path

Across all region-years, the three per-capita indicators are closely related: energy and CO2 (r = 0.98), GDP and energy (r = 0.94), GDP and CO2 (r = 0.91).

![Correlation matrix of the per-capita indicators](figures/correlation_matrix.png)

![GDP per capita and CO2 per capita, all region-years](figures/gdp_vs_co2_per_capita.png)

Within each region over time:

| Region | r (GDP, CO2 per capita) | What happened |
| --- | ---: | --- |
| Asia | 0.97 | Wealth and emissions rose together |
| South America | 0.94 | Wealth and emissions rose together, at a lower level |
| Africa | -0.04 | GDP grew, emissions stayed almost flat |
| Oceania | -0.07 | Emissions rose until the mid-2000s, then fell while GDP kept growing |
| North America | -0.73 | Emissions fell, mainly after the mid-2000s, while GDP grew |
| Europe | -0.81 | Emissions fell while GDP grew overall |

- **A correlation near zero does not mean the same thing everywhere.** Africa's emissions barely changed, while Oceania's rise and fall cancel each other out in a linear measure.
- **Europe needs context.** A large part of its decline falls in the early 1990s, when GDP per capita was not growing.

### 3. Economies need less energy, and energy has become less CO2-intensive

| Change 1990–2022 | Energy intensity (kWh per international-$) | CO2 intensity (g CO2 per kWh) |
| --- | ---: | ---: |
| Europe | -57 % | -23 % |
| Africa | -54 % | +2 % |
| Oceania | -47 % | -10 % |
| North America | -43 % | -15 % |
| Asia | -24 % | -6 % |
| South America | -14 % | -16 % |

![Energy intensity by region, 1990 to 2022](figures/energy_intensity_1990_2022.png)

![CO2 intensity of primary energy by region, 1990 to 2022](figures/co2_intensity_energy_1990_2022.png)

- **Primary energy, not electricity:** the values also cover transport, heating and industry.
- **Outliers were checked at country level.** Asia's peak in 1991 comes almost only from Kuwait, most likely from the burning oil wells in the Gulf War. Part of Africa's increase after 1992 comes from a jump in Nigeria's CO2 data, which could be a change in data collection.

### 4. Wealth drives emissions, lower energy intensity slows them down

The Kaya identity splits emissions into four factors:

> CO2 = Population × (GDP / Population) × (Energy / GDP) × (CO2 / Energy)

![Kaya factors by region, 1990 to 2022](figures/kaya_factors_1990_2022.png)

Values in 2022 compared to 1990 (1990 = 1, the four factors multiply to CO2):

| Region | CO2 | Population | GDP per capita | Energy intensity | CO2 intensity |
| --- | ---: | ---: | ---: | ---: | ---: |
| Africa | 2.21 | 2.25 | 2.09 | 0.46 | 1.02 |
| Asia | 3.41 | 1.49 | 3.18 | 0.76 | 0.94 |
| Europe | 0.64 | 1.06 | 1.82 | 0.43 | 0.77 |
| North America | 1.04 | 1.42 | 1.52 | 0.57 | 0.85 |
| Oceania | 1.37 | 1.53 | 1.88 | 0.53 | 0.90 |
| South America | 1.84 | 1.46 | 1.74 | 0.86 | 0.84 |

- **Africa is the exception:** population growth is a slightly stronger driver than GDP per capita.
- **North America has almost balanced growth and savings.** Its emissions peaked in 2007 and are now only 4 % above 1990.

### 5. A simple trend model is not a reliable forecast

A second-order polynomial regression (year → CO2 per capita) was trained on 1990–2015 and tested on 2016–2022:

| Region | MAE trend model | MAE baseline (value of 2015) | R² trend model (test) |
| --- | ---: | ---: | ---: |
| Asia | 0.91 t | 0.20 t | -47.72 |
| Europe | 0.90 t | 0.35 t | -8.18 |

The baseline simply assumes that nothing changes after 2015, and it is clearly more accurate than the model. The extrapolation to 2030 therefore only illustrates the past trend.

![Data and trend model until 2030 for Asia and Europe](figures/trend_model_2030.png)

## Approach

```mermaid
flowchart LR
    A[6 CSV files<br/>Our World in Data] --> B[pandas<br/>clean, map to regions, sum]
    B --> C[(SQLite<br/>4 tables)]
    C --> D[SQL<br/>self-joins, per-capita values, intensities]
    D --> E[Python<br/>charts, correlation, Kaya decomposition, trend model]
```

### Database design

```mermaid
erDiagram
    Regions ||--o{ Measurements : "has"
    Indicators ||--o{ Measurements : "is measured in"
    Categories ||--o{ Indicators : "classifies"

    Regions {
        VARCHAR Region_ID PK
        VARCHAR Region_Name
    }
    Categories {
        VARCHAR Category_ID PK
        VARCHAR Category_Name
    }
    Indicators {
        VARCHAR Indicator_ID PK
        VARCHAR Indicator_Name
        VARCHAR Unit
        VARCHAR Category_ID FK
    }
    Measurements {
        VARCHAR Region_ID PK, FK
        VARCHAR Indicator_ID PK, FK
        INTEGER Year_m PK
        REAL Value_m
    }
```

- **Easy to extend:** a new indicator, such as the share of renewables, only needs new rows, not a new table or column.
- **One value per region, indicator and year:** the three-column primary key of `Measurements` prevents duplicates.
- **Self-join:** all indicators are stored in one table, so the SQL queries join `Measurements` with itself to calculate ratios such as CO2 per capita or CO2 per kWh.

## Data quality: corrections after submission

The submitted version already limited the data to 1990–2022. An AI-assisted review of the project later pointed to an error in the data preparation: historical states were still included next to today's countries. The current version makes two corrections:

1. **Historical states are excluded.** States such as the USSR and East and West Germany were counted twice in the population, GDP or energy data, but not in the CO2 data. This made Europe's CO2 per capita in 1990 look too low (7.0 t instead of 11.2 t).
2. **Only complete country-years are kept.** A country counts in a given year only if CO2, GDP, population and energy are all available. Before, the population of countries without GDP or energy data was included, which mainly affected Oceania (9.6 t instead of 13.3 t per person in 2022).

The corrections changed some of the results noticeably:

| Correlation of GDP and CO2 per capita | Submitted | Corrected |
| --- | ---: | ---: |
| Europe | -0.47 | -0.81 |
| Oceania | -0.36 | -0.07 |
| Africa | 0.24 | -0.04 |
| Asia, South America, North America | 0.97, 0.94, -0.73 | unchanged |

## How to run

1. Clone the repository and install the libraries:
   ```bash
   pip install -r requirements.txt
   ```
2. Download the full data as CSV from the pages listed under [Data](#data) and place the files in the project folder. The file names must match the table.
3. Create the database tables:
   ```bash
   python run_sql.py SQL_Tables.sql
   ```
4. Run `Python_DataImport.ipynb` to clean and import the data.
5. Run `Python_visualisation.ipynb` for the charts, correlations, Kaya decomposition and trend model.
6. Optional: print the results of the SQL queries with `python run_sql.py SQL_Queries.sql`.

| File | Content |
| --- | --- |
| `SQL_Tables.sql` | Database schema |
| `SQL_Queries.sql` | Seven commented analysis queries |
| `requirements.txt` | Python libraries and versions |
| `run_sql.py` | Runs a `.sql` file against the database |
| `Python_DataImport.ipynb` | Data cleaning and import |
| `Python_visualisation.ipynb` | Charts, correlations, intensities, Kaya decomposition and trend model |
| `figures/` | Charts shown in this README |

## Data

All files come from Our World in Data (OWID), last accessed on 5 July 2026. OWID updates its datasets, so a newer download can give slightly different results. The CSV files are not part of this repository.

| Data | File name | Original source |
| --- | --- | --- |
| [CO2 emissions](https://ourworldindata.org/grapher/annual-co2-emissions-per-country) (t) | `annual-co2-emissions-per-country.csv` | Global Carbon Project |
| [GDP](https://ourworldindata.org/grapher/gdp-world-regions-stacked-area) (international-$, 2011 prices) | `gdp-world-regions-stacked-area.csv` | Maddison Project Database 2023 |
| [Primary energy consumption](https://ourworldindata.org/grapher/primary-energy-cons) (TWh) | `primary-energy-cons.csv` | Energy Institute, U.S. EIA, Smil (2017) |
| [Population](https://ourworldindata.org/grapher/population) | `population.csv` | UN World Population Prospects, HYDE, Gapminder |
| [Greenhouse gas emissions](https://ourworldindata.org/grapher/ghg-emissions-by-world-region) (t CO2-eq., incl. land use) | `ghg-emissions-by-world-region.csv` | Jones et al. |
| [World regions](https://ourworldindata.org/grapher/continents-according-to-our-world-in-data) | `continents-according-to-our-world-in-data.csv` | Our World in Data |

## Limitations

- **Coverage:** regional totals only include countries with complete data, so they are not full continental totals. Oceania, for example, consists of only two countries. The group of countries can also change between years.
- **Territorial emissions:** CO2 is counted where it is emitted. Emissions from imported goods, land-use change and international aviation and shipping are not included.
- **Energy data:** they cover commercially traded energy. Traditional biomass such as firewood is probably not included, which mainly affects Africa.
- **No proof of causes:** correlations and the Kaya decomposition show what changed together, not why. Possible reasons for falling emissions, such as efficiency, renewables or relocated industry, were not tested.
- **Greenhouse gases:** the data are imported but not analysed yet.

## Next steps

- Add the electricity mix (coal, gas, wind, solar) to explain the changes in CO2 intensity
- Apply the completeness filter to the greenhouse gas data and include them in the analysis
