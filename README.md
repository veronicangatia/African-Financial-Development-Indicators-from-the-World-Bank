# African Financial Development Indicators from the World Bank

An exploratory data analysis project examining long-run economic growth, population dynamics, and domestic credit availability across 54 African countries using World Bank indicators from 1960 to 2025.

The project combines **Python (pandas and visualisation libraries)** for data cleaning and visual analysis with **Microsoft SQL Server** for data validation and exploratory querying. It focuses not only on economic patterns, but also on the availability and limitations of the underlying data.

---

## Project overview

Economic growth, population change, and access to domestic finance are important dimensions of economic development. This project brings together three World Bank indicators to explore how these measures have evolved across African countries and to investigate whether country-year observations suggest relationships between them.

### Research questions

1. How has annual GDP growth across African countries changed from 1960 to 2025?
2. Which countries recorded the highest and lowest average GDP growth?
3. How did GDP growth patterns vary across countries during 2006–2025?
4. How has the combined population of the 54 countries changed over time?
5. Which African countries had the largest and smallest populations in 2025?
6. How has domestic credit provided by the financial sector (% of GDP) changed over time?
7. How complete is domestic credit data across African countries?
8. What relationship, if any, is visible between GDP growth and domestic credit?
9. What relationship, if any, is visible between annual population growth and domestic credit?

---

## Data sources

All three indicators are sourced from the **World Bank World Development Indicators (WDI)** database.

| Indicator | World Bank indicator code | Unit |
|---|---|---|
| GDP growth (annual %) | `NY.GDP.MKTP.KD.ZG` | Annual percentage |
| Population, total | `SP.POP.TOTL` | Number of people |
| Domestic credit provided by financial sector | `FS.AST.DOMS.GD.ZS` | Percentage of GDP |

**Geographic coverage:** 54 African countries, including North Africa  
**Time coverage:** 1960–2025  
**Observation level:** Country-year

The source files are downloaded as wide-format World Bank CSV exports. The project transforms them into a country-year analytical dataset.

---

## Tools and technologies

- **Python:** pandas, NumPy, requests
- **Visualisation:** Matplotlib, Seaborn, Plotly
- **SQL:** Microsoft SQL Server
- **Development environment:** Jupyter Notebook
- **Data source:** World Bank World Development Indicators
- **Version control:** Git and GitHub

---

## Project workflow

### 1. Data inspection and cleaning — Python

The three source datasets were inspected before transformation. The cleaning process included:

- Reviewing dataset dimensions, columns, data types, missing values, and duplicate records.
- Identifying and excluding non-country aggregates using the World Bank's official economy classification.
- Filtering the datasets to the 54 African countries included in the analysis.
- Reshaping the annual observations from wide format to long format.
- Assessing missing values by indicator, country, and year.
- Preserving the original long-format datasets and creating analysis copies where missing indicator values were excluded for specific calculations.
- Standardising country names across the three datasets.
- Checking country-year keys and validating one-to-one merges.
- Merging the indicators using an outer join so that available observations were retained even where another indicator was missing.
- Investigating unusual values and adding data-quality flags.

Missing observations were **not imputed**. This preserves the distinction between an unavailable value and an observed value.

### 2. Data quality checks

The final master dataset contains two quality flags:

- `GDP Growth Flag`: identifies GDP growth observations above 50% or below -30% for further investigation.
- `Domestic Credit Zero Flag`: identifies zero domestic credit observations for review.

These flags are screening indicators; they do not automatically establish that an observation is erroneous.

### 3. SQL Server analysis

The cleaned master CSV was imported into SQL Server as `dbo.africa_economic_indicators`.

The SQL analysis covers:

- Schema and data-type inspection
- Record counts, country coverage, and year coverage
- Missing-value checks
- GDP growth descriptive statistics and annual trends
- Best and worst GDP growth years, using a minimum reporting-country threshold
- Country rankings by average GDP growth
- Positive, negative, and zero GDP growth observations
- Country-level GDP growth volatility and historical-period comparisons
- Population distribution, rankings, and changes over time
- Domestic credit coverage by country and reporting trends by year
- Domestic credit descriptive statistics and country rankings
- Review of zero domestic credit observations and their effect on averages

### 4. Visual analysis — Python

The notebook produces the following visual analyses:

1. African GDP growth and reporting coverage, 1960–2025
2. Top and bottom 10 countries by average GDP growth
3. GDP growth heatmap by country, 2006–2025
4. Total population across the 54 countries, 1960–2025
5. Most and least populous African countries, 2025
6. Top 10 countries by population growth, 2006–2025
7. Domestic credit trends and reporting coverage, 2006–2025
8. Domestic credit data availability by country, 2006–2025
9. GDP growth versus domestic credit
10. Annual population growth versus domestic credit

The domestic credit visualisations focus on 2006–2025 to make the more recent reporting pattern easier to examine. The two relationship plots use country-year observations where both relevant measures are available.

---

## Dataset profile

The final analytical dataset has the following structure:

| Attribute | Result |
|---|---:|
| Countries | 54 |
| Years | 66 (1960–2025) |
| Total country-year records | 3,564 |
| Columns | 8 |
| Duplicate country-year records | 0 |

### Final dataset columns

| Column | Description |
|---|---|
| `Country Code` | Three-letter country identifier |
| `Country Name` | Standardised country name |
| `Year` | Observation year |
| `GDP Growth` | GDP growth (annual %) |
| `Population` | Total population |
| `Domestic Credit` | Domestic credit provided by financial sector (% of GDP) |
| `GDP Growth Flag` | Boolean flag for unusually extreme GDP growth values |
| `Domestic Credit Zero Flag` | Boolean flag for zero domestic credit observations |

### Missing data profile

| Indicator | Missing observations | Share of all records |
|---|---:|---:|
| GDP Growth | 415 | 11.64% |
| Population | 0 | 0.00% |
| Domestic Credit | 3,221 | 90.38% |

Population data is complete in the final country-year panel. Domestic credit has substantially lower coverage than the other indicators, which is an important limitation when interpreting comparisons and correlations.

### Data quality flags

- **14** GDP growth observations were flagged for further investigation using the stated screening thresholds.
- **8** zero domestic credit observations were flagged; all eight are for Malawi from 1980 to 1987.

The flagged observations were retained in the master dataset rather than silently removed.

---

## Selected findings

### Economic growth

- The average GDP growth across available country-year observations in the master dataset is approximately **3.90%**.
- Equatorial Guinea has the highest average GDP growth among the countries meeting the analysis threshold of at least 40 available GDP growth observations.
- The GDP growth heatmap shows substantial variation across countries and years, including periods of negative growth.

### Population

- The combined population represented by the 54 countries increased from approximately **283 million in 1960** to **1.55 billion in 2025**.
- Nigeria is the most populous country in the 2025 comparison, at approximately **237.5 million** people.
- Seychelles is the least populous country in the 2025 comparison, at approximately **0.12 million** people.
- Chad records the highest cumulative population growth in the 2006–2025 country comparison shown in the notebook.

### Domestic credit

- Only **343 of 3,564** country-year records have domestic credit observations (approximately **9.6%**).
- Domestic credit observations are available for **17 countries** in the full 1960–2025 panel.
- Coverage varies considerably across countries. In the 2006–2025 comparison, Tunisia has observations in all 20 years, while several countries have very limited coverage.
- The changing number of reporting countries should be considered when interpreting the annual average domestic credit trend.

### Relationships between indicators

The relationship analysis is based on paired country-year observations:

| Relationship | Paired observations | Pearson correlation |
|---|---:|---:|
| GDP growth and domestic credit | 343 | -0.1081 |
| Annual population growth and domestic credit | 343 | -0.5312 |

The GDP growth–domestic credit correlation is a very weak negative association in this pooled sample. The population growth–domestic credit correlation is more strongly negative.

These are **descriptive correlations, not evidence of causation**. They pool observations across countries and years, and domestic credit is available for only a small subset of the full panel. Differences between countries, changes over time, and the limited reporting coverage may influence the observed relationships.

---

## Visualisations

The following images are generated by the Jupyter Notebook. The paths below assume the image files are stored in a `visualisations/` folder in the repository.

### GDP growth

![African GDP growth and reporting coverage](visualisations/gdp_growth_trend.png)

![Average GDP growth by country](visualisations/gdp_growth_by_country.png)

![GDP growth heatmap, 2006–2025](visualisations/gdp_growth_heatmap.png)

### Population

![Total population across African countries](visualisations/population_growth_trend.png)

![Population distribution in 2025](visualisations/population_extremes_Africa_2025.png)

![Top 10 countries by population growth, 2006–2025](visualisations/population_by_country.png)

### Domestic credit

![Domestic credit trends and reporting coverage](visualisations/domestic_credit_trend.png)

![Domestic credit data availability by country](visualisations/domestic_credit_coverage.png)

### Relationships between indicators

![GDP growth versus domestic credit](visualisations/gdp_credit_relationship.png)

![Population growth versus domestic credit](visualisations/population_credit_relationship.png)

---

## Repository structure

```text
world-bank-economic-indicators/
│
├── data/
│   ├── raw/
│   │   ├── gdp_growth.csv
│   │   ├── population.csv
│   │   └── domestic_credit.csv
│   │
│   └── processed/
│       └── africa_economic_indicators_cleaned.csv
│
├── notebooks/
│   └── African Financial Development Indicators from the World Bank.ipynb
│
├── sql/
│   └── world-bank-economic-indicators.sql
│
├── visualisations/
│   ├── gdp_growth_trend.png
│   ├── gdp_growth_by_country.png
│   ├── gdp_growth_heatmap.png
│   ├── population_growth_trend.png
│   ├── population_extremes_Africa_2025.png
│   ├── population_by_country.png
│   ├── domestic_credit_trend.png
│   ├── domestic_credit_coverage.png
│   ├── gdp_credit_relationship.png
│   └── population_credit_relationship.png
│
└── README.md
```

---

## How to reproduce the analysis

### Requirements

- Python 3
- Jupyter Notebook
- Microsoft SQL Server and SQL Server Management Studio (SSMS)

### Python setup

Install the main Python dependencies:

```bash
pip install pandas numpy requests matplotlib seaborn plotly jupyter
```

1. Download the three World Bank CSV indicator files.
2. Place the files in the `data/raw/` folder.
3. Open the Jupyter Notebook in the `notebooks/` folder.
4. Update the notebook's input and output file paths to match the repository structure (the working notebook currently contains local Windows paths).
5. Run the notebook cells in order to inspect, clean, merge, validate, and visualise the data.

### SQL Server setup

1. Create a SQL Server database named `world-bank-economic-indicators`.
2. Import `africa_economic_indicators_cleaned.csv` into a table named `dbo.africa_economic_indicators`.
3. Open and run `world-bank-economic-indicators.sql` in SQL Server Management Studio.
4. Review the schema checks, data validation queries, and EDA result sets.

The SQL script assumes that the database and imported table already exist.

---

## Limitations and considerations

- Domestic credit data is sparse relative to GDP growth and population data. Analyses involving domestic credit therefore cover fewer country-year observations.
- Missing values were retained in the master dataset and were not imputed.
- Extreme GDP growth and zero domestic credit observations were flagged for review, not automatically treated as errors.
- Country-year averages and pooled correlations can conceal differences between individual countries.
- The relationship analysis is exploratory and does not control for other economic, institutional, or country-specific factors.
- The 2025 values reflect the World Bank data extract used for this project and may be subject to subsequent revision.

---

## Conclusion

This project builds a validated country-year dataset for 54 African countries and uses SQL and Python to explore economic growth, population change, and domestic credit availability over 1960–2025.

A key finding is that the three indicators do not have equal data coverage. Population is complete in the analytical panel, GDP growth has relatively high coverage, while domestic credit is sparse. This affects the scope and interpretation of financial-development comparisons and reinforces the importance of data-quality assessment alongside economic analysis.

The project demonstrates an end-to-end analytical workflow: sourcing public data, inspecting and cleaning it, validating and merging datasets, querying the results in SQL Server, and communicating patterns and limitations through visualisations.

---

## Data attribution

Data source: **World Bank — World Development Indicators (WDI)**.

- [World Bank Data](https://data.worldbank.org/)
- [World Bank Indicators API](https://api.worldbank.org/)

Please refer to the World Bank's data terms and attribution guidance when reusing the source data.
