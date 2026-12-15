-- 1. Load countries (one row per distinct country)
INSERT INTO countries (country_id, country_name)
SELECT ROW_NUMBER() OVER (ORDER BY country), country
FROM (SELECT DISTINCT TRIM(country) AS country
      FROM stg_emissions WHERE country IS NOT NULL) c;

-- 2. Load sectors (one row per distinct sector)
INSERT INTO sectors (sector_id, sector_name)
SELECT ROW_NUMBER() OVER (ORDER BY sector), sector
FROM (SELECT DISTINCT TRIM(sector) AS sector
      FROM stg_emissions WHERE sector IS NOT NULL) s;

-- 3. Load the fact table, replacing names with IDs
INSERT INTO emission_records (
    record_id, year, country_id, sector_id, population_million,
    gdp_per_capita_usd, energy_consumption_gwh, energy_per_capita_kwh,
    renewable_energy_share_pct, fossil_fuel_share_pct, energy_efficiency_index,
    urbanization_pct, average_temperature_c, weather_index, carbon_emissions_mtco2e)
SELECT s.record_id, s.year, c.country_id, sec.sector_id, s.population_million,
       s.gdp_per_capita_usd, s.energy_consumption_gwh, s.energy_per_capita_kwh,
       s.renewable_energy_share_pct, s.fossil_fuel_share_pct, s.energy_efficiency_index,
       s.urbanization_pct, s.average_temperature_c, s.weather_index, s.carbon_emissions_mtco2e
FROM stg_emissions s
JOIN countries c   ON c.country_name  = TRIM(s.country)
JOIN sectors   sec ON sec.sector_name = TRIM(s.sector);