# Carbon Emissions & Energy Consumption: SQL Analysis

A SQL project in **PostgreSQL** that loads, cleans, models and analyses a dataset of carbon emissions and energy consumption across 20 countries and 6 economic sectors (2015 to 2024).

> **Note on the data:** the dataset is **synthetic**, built for practice (its data dictionary describes `weather_index` as synthetic, and country-level values such as population vary from row to row). The project demonstrates SQL skills such as data cleaning, schema design and analytical queries. The results are findings about this dataset, not real-world statistics.

---

## Project Goals

- Load a raw CSV into PostgreSQL using a staging table
- Check data quality and document the issues found
- Design a normalised schema (lookup tables plus a fact table)
- Answer business questions with SQL, from basic aggregations to window functions

## Tools

- PostgreSQL (with pgAdmin 4 for the CSV import)
- VS Code with the SQLTools extension
- Git and GitHub

## Dataset

| Property | Value |
|---|---|
| Records | 12,000 |
| Variables | 15 |
| Years | 2015 to 2024 |
| Countries | 20 |
| Economic sectors | 6 |
| Data dictionary | `data/data_dictionary.csv` |

Main columns: `year`, `country`, `sector`, `population_million`, `gdp_per_capita_usd`, `energy_consumption_gwh`, `energy_per_capita_kwh`, `renewable_energy_share_pct`, `fossil_fuel_share_pct`, `energy_efficiency_index`, `urbanization_pct`, `average_temperature_c`, `weather_index`, `carbon_emissions_mtco2e`.

## Repository Structure

```
carbon-emissions-sql-analysis/
├── README.md
├── .gitignore
├── data/
│   ├── carbon_emissions_energy_consumption.csv
│   └── data_dictionary.csv
├── sql/
│   ├── 01_create_staging.sql
│   ├── 03_data_quality_checks.sql
│   ├── 04_create_schema.sql
│   ├── 05_load_clean_data.sql
│   ├── 06_basic_queries.sql
│   ├── 07_intermediate_queries.sql
│   └── 08_advanced_queries.sql
└── images/
```

## Environment Setup

This section documents how the development environment was set up, step by step.

### Step 1: Install PostgreSQL

1. Download the installer from [postgresql.org/download](https://www.postgresql.org/download/) (Windows installer from EDB).
2. Run the installer and keep the defaults, making sure these components are selected: **PostgreSQL Server**, **pgAdmin 4** and **Command Line Tools**.
3. Set a password for the default `postgres` user (keep it private; it is not stored in this repo).
4. Keep the default port `5432` and finish the installation.
5. Open **pgAdmin 4**, enter the password, and expand *Servers > PostgreSQL* to confirm the server is running.

### Step 2: Create the database

In pgAdmin 4: right-click **Databases > Create > Database**, name it `carbon_emissions`, and click **Save**.

### Step 3: Set up VS Code to run SQL

1. Open the Extensions panel in VS Code and install:
   - **SQLTools**
   - **SQLTools PostgreSQL/Cockroach Driver**
2. If anything behaves oddly after installing, run **Reload Window** from the Command Palette (`Ctrl+Shift+P`).

### Step 4: Connect VS Code to the database

1. Click the SQLTools icon in the sidebar and choose **Add New Connection > PostgreSQL**.
2. Fill in the connection settings:

   | Field | Value |
   |---|---|
   | Connection name | `carbon_emissions_local` |
   | Server | `localhost` |
   | Port | `5432` |
   | Database | `carbon_emissions` |
   | Username | `postgres` |
   | Password | Ask on connect |

3. Click **Test Connection**; it should report success.
4. Click **Save Connection**, then select it in the sidebar and choose **Connect**. Enter the password when prompted.
5. A scratch file (`carbon_emissions_local.session.sql`) opens. Verify the connection by running:

   ```sql
   SELECT 1;
   SELECT current_database();   -- should return carbon_emissions
   ```

To run a query: select it in the editor, right-click, and choose **Run Selected Query** (or press `Ctrl+E` twice). Results open in a panel beside the editor.

> The scratch file is ignored by Git (`*.session.sql` is in `.gitignore`).

### Step 5: Import the CSV (pgAdmin)

1. Run `sql/01_create_staging.sql` in VS Code to create the empty `stg_emissions` table.
2. In pgAdmin, go to *carbon_emissions > Schemas > public > Tables*, right-click `stg_emissions`, and choose **Import/Export Data**.
3. Select **Import**, pick `data/carbon_emissions_energy_consumption.csv`, set **Format** to `csv`, turn **Header** on, and set the delimiter to a comma.
4. Click **OK**, then check the result with `SELECT COUNT(*) FROM stg_emissions;` (expected: 12,000).

### Step 6: Version control with Git and GitHub

1. Create an empty public repository on GitHub named `carbon-emissions-sql-analysis` (without a README).
2. In the VS Code terminal, from the project folder:

   ```bash
   git init
   git add .
   git commit -m "Initial commit: add dataset"
   git branch -M main
   git remote add origin https://github.com/<your-username>/carbon-emissions-sql-analysis.git
   git push -u origin main
   ```

   Replace `<your-username>` with your own GitHub username (without the angle brackets).
3. GitHub no longer accepts account passwords for Git operations. Sign in through the browser prompt, or use a **personal access token** as the password.
4. After each piece of work:

   ```bash
   git add .
   git commit -m "Describe what was added"
   git push
   ```

### Troubleshooting notes

| Problem | Fix |
|---|---|
| `Cannot read properties of null (reading 'startsWith')` in SQLTools | Re-check that every connection field is filled in, make sure both SQLTools extensions are installed, then run **Reload Window** |
| `DOUBLE` type rejected in PostgreSQL | Use `DOUBLE PRECISION` |
| `remote origin already exists` | Use `git remote set-url origin <url>` instead of `git remote add` |
| `Password authentication is not supported` on push | Sign in via the browser or use a personal access token |

---

## How to Run

1. Create a PostgreSQL database named `carbon_emissions`.
2. Run `sql/01_create_staging.sql` to create the `stg_emissions` table.
3. Import `data/carbon_emissions_energy_consumption.csv` into `stg_emissions` (pgAdmin: right-click the table, Import/Export Data, CSV, header on, comma delimiter).
4. Run the remaining files in numeric order.

---

## 1. Data Import

The raw CSV is loaded into a staging table, `stg_emissions`, with no changes. Cleaning and restructuring happen afterwards in SQL.


---

## 2. Data Quality Checks

Script: `sql/03_data_quality_checks.sql`

| Check | Result | Verdict |
|---|---|---|
| Total rows | 12,000 | OK |
| Duplicate `record_id` | None | OK |
| Distinct countries / sectors / years | 20 / 6 / 10 (2015 to 2024) | OK |
| Spelling, spacing or case variants in country and sector | None | OK |
| Missing values | `gdp_per_capita_usd`: 144, `renewable_energy_share_pct`: 96, `energy_efficiency_index`: 72; all other columns: 0 | Small (0.6% to 1.2% of rows) |
| Negative or out-of-range values | 0 | OK |
| Renewable share + fossil share above 100% | 5,641 rows (about 47%) | Inconsistency, see below |
| `carbon_emissions_mtco2e` range | min 27.42, avg 1,373.69, max 19,909.79 | Right-skewed |
| `energy_consumption_gwh` range | min 50, avg 1,320.68, max 19,151.49 | Right-skewed |

### How the issues were handled

- **Missing values:** kept as `NULL` rather than filled in, so no data is invented. Aggregate functions such as `AVG()` and `SUM()` skip NULLs. Where values are grouped into bands with `CASE WHEN`, NULLs get their own "Unknown" band.
- **Shares above 100%:** each share is between 0 and 100 on its own, but in about 47% of rows the two add up to more than 100, so they are not complementary. Rows were **not removed**, because that would discard nearly half the data. Both columns are kept as given, and no analysis assumes they sum to 100%.

![Missing values](images/03_missing_values.png)
![Share check](images/04_share_over_100.png)

---

## 3. Schema Design

The staging table is split into two lookup tables and one fact table. Country-level columns (population, GDP, urbanisation, temperature) vary between rows of the same country and year, so they remain in the fact table.

```
countries (country_id PK, country_name)
sectors   (sector_id PK, sector_name)
emission_records (
    record_id PK, year,
    country_id FK -> countries, sector_id FK -> sectors,
    population_million, gdp_per_capita_usd,
    energy_consumption_gwh, energy_per_capita_kwh,
    renewable_energy_share_pct, fossil_fuel_share_pct,
    energy_efficiency_index, urbanization_pct,
    average_temperature_c, weather_index,
    carbon_emissions_mtco2e
)
```

Scripts: `sql/04_create_schema.sql` and `sql/05_load_clean_data.sql`

| Table | Rows |
|---|---|
| countries | _TODO (expect 20)_ |
| sectors | _TODO (expect 6)_ |
| emission_records | _TODO (expect 12,000)_ |

![ERD](images/erd.png)

---

## 4. Analysis

Each question below has its query in the matching `.sql` file, a screenshot of the result, and the finding.

### Basic (`sql/06_basic_queries.sql`)

_TODO: add each question, the key finding and a screenshot as you complete it._

1. Which 5 countries have the highest total emissions?
   - **Finding:** _TODO_
2. Which sector emits the most?
   - **Finding:** _TODO_

### Intermediate (`sql/07_intermediate_queries.sql`)

_TODO_

### Advanced (`sql/08_advanced_queries.sql`)

_TODO_

---

## Key Takeaways

_TODO: write 3 to 5 bullet points once the analysis is finished._

## Skills Demonstrated

- Staging tables and CSV import with PostgreSQL and pgAdmin
- Data quality checks and handling of missing or inconsistent values
- Schema design with primary keys, foreign keys and lookup tables
- `INSERT ... SELECT` for transforming and loading data
- Joins, `GROUP BY`, `HAVING`, `CASE WHEN`, CTEs and window functions

## Author

**Aakash**
GitHub: [akashpayal1989000-prog](https://github.com/akashpayal1989000-prog)