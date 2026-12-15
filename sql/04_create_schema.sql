-- Lookup table: one row per country
CREATE TABLE countries (
    country_id   INT PRIMARY KEY,
    country_name VARCHAR(100) UNIQUE NOT NULL
);

-- Lookup table: one row per economic sector
CREATE TABLE sectors (
    sector_id   INT PRIMARY KEY,
    sector_name VARCHAR(100) UNIQUE NOT NULL
);

-- Fact table: one row per record from the dataset
CREATE TABLE emission_records (
    record_id                   INT PRIMARY KEY,
    year                        INT NOT NULL,
    country_id                  INT NOT NULL REFERENCES countries(country_id),
    sector_id                   INT NOT NULL REFERENCES sectors(sector_id),
    population_million          DOUBLE PRECISION,
    gdp_per_capita_usd          DOUBLE PRECISION,
    energy_consumption_gwh      DOUBLE PRECISION,
    energy_per_capita_kwh       DOUBLE PRECISION,
    renewable_energy_share_pct  DOUBLE PRECISION,
    fossil_fuel_share_pct       DOUBLE PRECISION,
    energy_efficiency_index     DOUBLE PRECISION,
    urbanization_pct            DOUBLE PRECISION,
    average_temperature_c       DOUBLE PRECISION,
    weather_index               DOUBLE PRECISION,
    carbon_emissions_mtco2e     DOUBLE PRECISION
);