-- SQL queries:
-- 4 questions:
-- 1. How much CO2 does each region emit? (JOIN + sort)
-- 2. Which indicators are stored and what type are they? (JOIN over Categories)
-- 3. How do wealth, energy and emissions compare per person and region? (self-join: combining three metrics)
-- 4. The same per-capita values over all years 1990-2022 (time series for trends and correlation)
--
-- name column is referred to as AS ..., easier for Python later (own spelling)

-- Query 1: CO2 emissions per region in 2022
--
-- How the query works:
--
-- FROM Measurements JOIN Regions ON ... links each measurement value to the corresponding region so that we can display the region name (as the Measurements table only contains the code)
-- WHERE filters by the CO2 metric and the year 2022
-- ORDER BY ... DESC sorts in descending order (highest value first)
-- Value / 1000000000 converts tonnes to billions of tonnes (easier to read)

-- Query 1: CO2 emissions per region in 2022
SELECT
    Regions.Region_Name AS Region,
    Measurements.Value_m / 1000000000.0 AS CO2_Mrd_t
FROM Measurements
JOIN Regions ON Measurements.Region_ID = Regions.Region_ID
WHERE Measurements.Indicator_ID = 'CO2'
  AND Measurements.Year_m = 2022
ORDER BY Measurements.Value_m DESC;

-- Query 2: The indicator catalogue
--
-- JOIN over the Categories table shows why the 4th table exists: every indicator is classified as environmental / economic / social / energy

-- Query 2: All indicators with unit and category
SELECT
    Indicators.Indicator_ID,
    Indicators.Indicator_Name,
    Indicators.Unit,
    Categories.Category_Name
FROM Indicators
JOIN Categories ON Indicators.Category_ID = Categories.Category_ID
ORDER BY Categories.Category_Name, Indicators.Indicator_ID;

-- Query 3: Per-capita values per region in 2022 (self-join)
--
-- The problem: CO2, GDP, energy and population are stored as separate rows in the same table, Measurements. To calculate the ratios (e.g. CO2 / population), the values must appear side by side in a single row.
--
-- Solution: self-join: We use Measurements several times and give it aliases (AS m_co2, AS m_pop, AS m_gdp, AS m_tec). The join is based on the same region and the same year. The WHERE clause then ensures that each alias contains only the rows of its indicator. Now we can simply calculate m_co2.Value_m / m_pop.Value_m and so on.
--
-- This is the core query of the project: it shows how wealth, energy use and emissions compare.

-- Query 3: CO2, GDP and energy per person and region in 2022
SELECT
    Regions.Region_Name AS Region,
    m_co2.Value_m / m_pop.Value_m                 AS CO2_per_capita_t,
    m_gdp.Value_m / m_pop.Value_m                 AS GDP_per_capita_usd,
    m_tec.Value_m * 1000000000.0 / m_pop.Value_m  AS Energy_per_capita_kWh
FROM Measurements AS m_co2
JOIN Measurements AS m_pop
     ON m_co2.Region_ID = m_pop.Region_ID AND m_co2.Year_m = m_pop.Year_m
JOIN Measurements AS m_gdp
     ON m_co2.Region_ID = m_gdp.Region_ID AND m_co2.Year_m = m_gdp.Year_m
JOIN Measurements AS m_tec
     ON m_co2.Region_ID = m_tec.Region_ID AND m_co2.Year_m = m_tec.Year_m
JOIN Regions ON m_co2.Region_ID = Regions.Region_ID
WHERE m_co2.Indicator_ID = 'CO2'
  AND m_pop.Indicator_ID = 'POP'
  AND m_gdp.Indicator_ID = 'GDP'
  AND m_tec.Indicator_ID = 'TEC'
  AND m_co2.Year_m = 2022
ORDER BY CO2_per_capita_t DESC;

-- Query 4: The same self-join for all years 1990-2022
--
-- Identical logic, only without fixing the year. Sorted by region and year so that the time series are neatly arranged one below the other. The result is used in the visualisation notebook for the correlation analysis and the trend model.

-- Query 4: per-capita time series for all regions
SELECT
    Regions.Region_Name AS Region,
    m_co2.Year_m AS Year,
    m_co2.Value_m / m_pop.Value_m                 AS CO2_per_capita_t,
    m_gdp.Value_m / m_pop.Value_m                 AS GDP_per_capita_usd,
    m_tec.Value_m * 1000000000.0 / m_pop.Value_m  AS Energy_per_capita_kWh
FROM Measurements AS m_co2
JOIN Measurements AS m_pop
     ON m_co2.Region_ID = m_pop.Region_ID AND m_co2.Year_m = m_pop.Year_m
JOIN Measurements AS m_gdp
     ON m_co2.Region_ID = m_gdp.Region_ID AND m_co2.Year_m = m_gdp.Year_m
JOIN Measurements AS m_tec
     ON m_co2.Region_ID = m_tec.Region_ID AND m_co2.Year_m = m_tec.Year_m
JOIN Regions ON m_co2.Region_ID = Regions.Region_ID
WHERE m_co2.Indicator_ID = 'CO2'
  AND m_pop.Indicator_ID = 'POP'
  AND m_gdp.Indicator_ID = 'GDP'
  AND m_tec.Indicator_ID = 'TEC'
ORDER BY Region, Year;

-- Query 5: CO2 intensity of primary energy (g CO2 per kWh), all regions and years
-- Units: t to g (* 1000000), TWh to kWh (* 1000000000)
SELECT
    Regions.Region_Name AS Region,
    m_co2.Year_m AS Year,
    (m_co2.Value_m * 1000000.0) / (m_tec.Value_m * 1000000000.0) AS CO2_per_kWh_g
FROM Measurements AS m_co2
JOIN Measurements AS m_tec
     ON m_co2.Region_ID = m_tec.Region_ID AND m_co2.Year_m = m_tec.Year_m
JOIN Regions ON m_co2.Region_ID = Regions.Region_ID
WHERE m_co2.Indicator_ID = 'CO2'
  AND m_tec.Indicator_ID = 'TEC'
ORDER BY Region, Year;

-- Query 6: Energy intensity (kWh per international-$ of GDP), all regions and years
SELECT
    Regions.Region_Name AS Region,
    m_tec.Year_m AS Year,
    (m_tec.Value_m * 1000000000.0) / m_gdp.Value_m AS kWh_per_intd_GDP
FROM Measurements AS m_gdp
JOIN Measurements AS m_tec
     ON m_gdp.Region_ID = m_tec.Region_ID AND m_gdp.Year_m = m_tec.Year_m
JOIN Regions ON m_gdp.Region_ID = Regions.Region_ID
WHERE m_gdp.Indicator_ID = 'GDP'
  AND m_tec.Indicator_ID = 'TEC'
ORDER BY Region, Year;

-- Query 7: The four totals for the Kaya decomposition (CO2, population, GDP, energy)
SELECT
        Regions.Region_Name AS Region,
        m_tec.Year_m AS Year,
        m_co2.value_m AS CO2,
        m_pop.value_m AS POP,
        m_gdp.value_m AS GDP,
        m_tec.value_m AS TEC
        
FROM Measurements AS m_co2
JOIN Measurements AS m_pop
     ON m_co2.Region_ID = m_pop.Region_ID AND m_co2.Year_m = m_pop.Year_m
JOIN Measurements AS m_gdp
     ON m_co2.Region_ID = m_gdp.Region_ID AND m_co2.Year_m = m_gdp.Year_m
JOIN Measurements AS m_tec
     ON m_co2.Region_ID = m_tec.Region_ID AND m_co2.Year_m = m_tec.Year_m
JOIN Regions ON m_co2.Region_ID = Regions.Region_ID
WHERE m_co2.Indicator_ID = 'CO2'
  AND m_pop.Indicator_ID = 'POP'
  AND m_gdp.Indicator_ID = 'GDP'
  AND m_tec.Indicator_ID = 'TEC'
ORDER BY Region, Year;
