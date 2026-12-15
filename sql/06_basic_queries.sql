-- 1. Dataset overview: how big is the loaded data?
SELECT COUNT(*)                                          AS records,
       COUNT(DISTINCT country_id)                        AS countries,
       COUNT(DISTINCT sector_id)                         AS sectors,
       MIN(year)                                         AS first_year,
       MAX(year)                                         AS last_year,
       ROUND(SUM(carbon_emissions_mtco2e)::numeric, 1)   AS total_co2_mt
FROM emission_records;

-- 2. Which 5 countries have the highest total emissions?
SELECT c.country_name,
       ROUND(SUM(e.carbon_emissions_mtco2e)::numeric, 1) AS total_co2_mt
FROM emission_records e
JOIN countries c ON c.country_id = e.country_id
GROUP BY c.country_name
ORDER BY total_co2_mt DESC
LIMIT 5;

-- 3. Which sector emits the most, and what share of the total is it?
SELECT s.sector_name,
       ROUND(SUM(e.carbon_emissions_mtco2e)::numeric, 1) AS total_co2_mt,
       ROUND((100 * SUM(e.carbon_emissions_mtco2e)
              / SUM(SUM(e.carbon_emissions_mtco2e)) OVER ())::numeric, 1) AS pct_of_total
FROM emission_records e
JOIN sectors s ON s.sector_id = e.sector_id
GROUP BY s.sector_name
ORDER BY total_co2_mt DESC;

-- 4. How do total emissions change year by year?
SELECT year,
       ROUND(SUM(carbon_emissions_mtco2e)::numeric, 1) AS total_co2_mt
FROM emission_records
GROUP BY year
ORDER BY year;

-- 5. Which 10 countries have the highest average energy consumption per record?
SELECT c.country_name,
       ROUND(AVG(e.energy_consumption_gwh)::numeric, 1) AS avg_energy_gwh
FROM emission_records e
JOIN countries c ON c.country_id = e.country_id
GROUP BY c.country_name
ORDER BY avg_energy_gwh DESC
LIMIT 10;

-- 6. How many records does each sector have, and what is its average emission per record?
SELECT s.sector_name,
       COUNT(*)                                          AS records,
       ROUND(AVG(e.carbon_emissions_mtco2e)::numeric, 1) AS avg_co2_mt
FROM emission_records e
JOIN sectors s ON s.sector_id = e.sector_id
GROUP BY s.sector_name
ORDER BY avg_co2_mt DESC;