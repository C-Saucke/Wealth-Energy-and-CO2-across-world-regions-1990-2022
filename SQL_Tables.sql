-- Region_ID = Shortend (e.g. 'EU'), is the PRIMARY KEY → only one PRIMARY KEY allowed

CREATE TABLE IF NOT EXISTS Regions (
    Region_ID VARCHAR(10) NOT NULL,
    Region_Name VARCHAR(100) NOT NULL,
    PRIMARY KEY (Region_ID)
);

-- Categories = what type the key figures are (environmental, economic, social, energy) → the optional 4th table

CREATE TABLE IF NOT EXISTS Categories (
    Category_ID VARCHAR(10) NOT NULL,
    Category_Name VARCHAR(100) NOT NULL,
    PRIMARY KEY (Category_ID)
);

-- This table explains what the five key figures mean and the units in which they are measured. Category_ID is a FOREIGN KEY: it shows to an already existing value in Categories

CREATE TABLE IF NOT EXISTS Indicators (
    Indicator_ID VARCHAR(10) NOT NULL,
    Indicator_Name VARCHAR(100) NOT NULL,
    Unit VARCHAR(50) NOT NULL,
    Category_ID VARCHAR(10) NOT NULL,
    PRIMARY KEY (Indicator_ID),
    FOREIGN KEY (Category_ID) REFERENCES Categories(Category_ID)
);

-- The main data table. One row = one measurement (e.g. "Europe, CO2, 2022, 5.1 billion tonnes").
--
-- The primary key here consists of three columns combined (Region + Key figure + Year), because only this combination uniquely identifies a row.

CREATE TABLE IF NOT EXISTS Measurements (
    Region_ID VARCHAR(10) NOT NULL,
    Indicator_ID VARCHAR(10) NOT NULL,
    Year_m INTEGER NOT NULL,
    Value_m REAL NOT NULL,
    PRIMARY KEY (Region_ID, Indicator_ID, Year_m),
    FOREIGN KEY (Region_ID) REFERENCES Regions(Region_ID),
    FOREIGN KEY (Indicator_ID) REFERENCES Indicators(Indicator_ID)
);

SELECT * FROM Regions;
