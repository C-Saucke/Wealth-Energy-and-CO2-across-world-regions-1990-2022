## Wealth, Energy and CO2 across world regions (1990-2022)

This is initially a university semester project (grade 1.0), which I later improved and developed further. What is still missing, are the GreenHouseGases. The Data is already integrated, but I have not run any analysis yet.

## Questions to Answer
- How much CO2 does each world region emit?
- How do wealth, energy use and CO2 compare per person?
- How did this change between 1990 and 2022 and how does a future outlook might look like?

## Tools
- Python (pandas, seaborn, scikit-learn)
- SQL (SQLite)
- Jupyter Notebooks in VS Code

## Key results
Across regions and years, wealth, energy consumption and CO2 per capita are strongly correlated. Within the regions over time it differs: in Asia (r = 0.97) and South America (r = 0.94) wealth and emissions rise together, while in Europe (r = -0.81) and North America (r = -0.73) per capita emissions fell although wealth grew. Africa (r = -0.04) and Oceania (r = -0.07) show no clear linear relationship. The trend model extrapolates a slight decrease for Europe and a further increase for Asia.

## Run and Structure
1. Install the libraries: `pip install pandas seaborn scikit-learn ipykernel`
2. Download the data (see Data)
3. Create the tables: `python run_sql.py SQL_Tables.sql` (database schema, 4 Tables)
4. Run `Python_DataImport.ipynb` (cleaning the data and import it)
5. Run `Python_visualisation.ipynb` (charts, correlations, trend model)

## Data
- Our World in Data: Global Energy consumption. Online: https://ourworldindata.org/grapher/primary-energy-cons, last access: 05.07.2026.

- Our World in Data: CO2 emissions. Online: https://ourworldindata.org/grapher/annual-co2-emissions-per-country, last access: 05.07.2026.

- Our World in Data: GHG emissions by world region. Online: https://ourworldindata.org/grapher/ghg-emissions-by-world-region?country=OWID_OCE~Asia+%28excl.+China+and+India%29~CHN~IND~OWID_AFR~OWID_SAM~North+America+%28excl.+USA%29~USA, last access: 05.07.2026.

- Our World in Data: Population. Online: https://ourworldindata.org/grapher/population, last access: 05.07.2026.

- Our World in Data: GDP by world regions. Online: https://ourworldindata.org/grapher/gdp-world-regions-stacked-area, last access: 05.07.2026.

- World Regions according to Our World in Data. Online: https://ourworldindata.org/grapher/continents-according-to-our-world-in-data, last access: 05.07.2026.

## Limitations
- Only countries and years with complete data (Energy, CO2, GDP, ...) are included
- The trend model does not perform well for 2016-2022 and is no reliable forecast
- The GHG are still to be included in the analysis