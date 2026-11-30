USE [world-bank-economic-indicators];

-- data-type report
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'africa_economic_indicators'
ORDER BY ORDINAL_POSITION;

--- Correcting Data Types
-- 1. CONVERT COUNTRY CODE
ALTER TABLE dbo.africa_economic_indicators
ALTER COLUMN Country_Code VARCHAR(3) NOT NULL;


-- 2. INCREASE COUNTRY NAME CAPACITY
ALTER TABLE dbo.africa_economic_indicators
ALTER COLUMN Country_Name NVARCHAR(100) NOT NULL;


-- 3. CONVERT YEAR
ALTER TABLE dbo.africa_economic_indicators
ALTER COLUMN [Year] INT NOT NULL;


-- 4. CONVERT POPULATION TO WHOLE NUMBER
ALTER TABLE dbo.africa_economic_indicators
ALTER COLUMN Population BIGINT NOT NULL;


-- 5. CONVERT GDP GROWTH FLAG TO BOOLEAN
ALTER TABLE dbo.africa_economic_indicators
ALTER COLUMN GDP_Growth_Flag BIT NOT NULL;


-- 6. CONVERT DOMESTIC CREDIT FLAG TO BOOLEAN
ALTER TABLE dbo.africa_economic_indicators
ALTER COLUMN Domestic_Credit_Zero_Flag BIT NOT NULL;


-- number of records
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT [Country_Code]) AS Unique_Countries,
    COUNT(DISTINCT [Year]) AS Unique_Years,
    MIN([Year]) AS First_Year,
    MAX([Year]) AS Last_Year
FROM dbo.africa_economic_indicators;

SELECT TOP 10 *
FROM dbo.africa_economic_indicators
ORDER BY [Country_Code], [Year];

-- missing values
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN [GDP_Growth] IS NULL
        THEN 1 ELSE 0 END) AS Missing_GDP_Growth,

    SUM(CASE WHEN [Population] IS NULL
        THEN 1 ELSE 0 END) AS Missing_Population,

    SUM(CASE WHEN [Domestic_Credit] IS NULL
        THEN 1 ELSE 0 END) AS Missing_Domestic_Credit,

    SUM(CASE WHEN [GDP_Growth_Flag] IS NULL
        THEN 1 ELSE 0 END) AS Missing_GDP_Flag,

    SUM(CASE WHEN [Domestic_Credit_Zero_Flag] IS NULL
        THEN 1 ELSE 0 END) AS Missing_Credit_Flag

FROM dbo.africa_economic_indicators;

--- Exploratory Data Analysis (EDA)
-- GDP growth statistics

SELECT
    COUNT([GDP_Growth]) AS Available_Observations,
    COUNT(DISTINCT [Country_Code]) AS Countries,
    MIN([GDP_Growth]) AS Minimum_GDP_Growth,
    MAX([GDP_Growth]) AS Maximum_GDP_Growth,
    AVG([GDP_Growth]) AS Average_GDP_Growth,
    STDEV([GDP_Growth]) AS GDP_Growth_Std_Deviation
FROM dbo.africa_economic_indicators;

--Average GDP growth by year

SELECT
    [Year],
    COUNT([GDP_Growth]) AS Reporting_Countries,
    ROUND(AVG([GDP_Growth]), 2) AS Average_GDP_Growth,
    ROUND(MIN([GDP_Growth]), 2) AS Lowest_GDP_Growth,
    ROUND(MAX([GDP_Growth]), 2) AS Highest_GDP_Growth
FROM dbo.africa_economic_indicators
GROUP BY [Year]
ORDER BY [Year];

-- the best and worst years

SELECT TOP 10
    [Year],
    COUNT([GDP_Growth]) AS Reporting_Countries,
    ROUND(AVG([GDP_Growth]), 2) AS Average_GDP_Growth
FROM dbo.africa_economic_indicators
GROUP BY [Year]
HAVING COUNT([GDP_Growth]) >= 40
ORDER BY AVG([GDP_Growth]) DESC;

SELECT TOP 10
    [Year],
    COUNT([GDP_Growth]) AS Reporting_Countries,
    ROUND(AVG([GDP_Growth]), 2) AS Average_GDP_Growth
FROM dbo.africa_economic_indicators
GROUP BY [Year]
HAVING COUNT([GDP_Growth]) >= 40
ORDER BY AVG([GDP_Growth]) ASC;

-- Ranking countries by average GDP growth

SELECT TOP 10
    [Country_Name],
    [Country_Code],
    COUNT([GDP_Growth]) AS Available_Years,
    ROUND(AVG([GDP_Growth]), 2) AS Average_GDP_Growth
FROM dbo.africa_economic_indicators
GROUP BY [Country_Name], [Country_Code]
ORDER BY AVG([GDP_Growth]) DESC;


SELECT TOP 10
    [Country_Name],
    [Country_Code],
    COUNT([GDP_Growth]) AS Available_Years,
    ROUND(AVG([GDP_Growth]), 2) AS Average_GDP_Growth
FROM dbo.africa_economic_indicators
GROUP BY [Country_Name], [Country_Code]
ORDER BY AVG([GDP_Growth]) ASC;

-- Positive versus negative GDP growth

SELECT
    [Year],

    COUNT([GDP_Growth]) AS Reporting_Countries,

    SUM(CASE
        WHEN [GDP_Growth] > 0 THEN 1
        ELSE 0
    END) AS Positive_Growth_Countries,

    SUM(CASE
        WHEN [GDP_Growth] < 0 THEN 1
        ELSE 0
    END) AS Negative_Growth_Countries,

    SUM(CASE
        WHEN [GDP_Growth] = 0 THEN 1
        ELSE 0
    END) AS Zero_Growth_Countries

FROM dbo.africa_economic_indicators
GROUP BY [Year]
ORDER BY [Year];

---individual observations

SELECT TOP 10
    [Country_Name],
    [Country_Code],
    [Year],
    [GDP_Growth]
FROM dbo.africa_economic_indicators
WHERE [GDP_Growth] IS NOT NULL
ORDER BY [GDP_Growth] DESC;

SELECT TOP 10
    [Country_Name],
    [Country_Code],
    [Year],
    [GDP_Growth]
FROM dbo.africa_economic_indicators
WHERE [GDP_Growth] IS NOT NULL
ORDER BY [GDP_Growth] ASC;

---Country Performance Analysis
-- Ranking countries by average GDP growth

SELECT TOP 15
    Country_Name,
    Country_Code,
    COUNT(GDP_Growth) AS Available_Years,
    ROUND(AVG(GDP_Growth), 2) AS Average_GDP_Growth
FROM dbo.africa_economic_indicators
GROUP BY Country_Name, Country_Code
HAVING COUNT(GDP_Growth) >= 40
ORDER BY AVG(GDP_Growth) DESC;


SELECT TOP 15
    Country_Name,
    Country_Code,
    COUNT(GDP_Growth) AS Available_Years,
    ROUND(AVG(GDP_Growth), 2) AS Average_GDP_Growth
FROM dbo.africa_economic_indicators
GROUP BY Country_Name, Country_Code
HAVING COUNT(GDP_Growth) >= 40
ORDER BY AVG(GDP_Growth) ASC;

-- GDP growth across historical periods
SELECT
    CASE
        WHEN Year BETWEEN 1960 AND 1979 THEN '1960-1979'
        WHEN Year BETWEEN 1980 AND 1999 THEN '1980-1999'
        WHEN Year BETWEEN 2000 AND 2009 THEN '2000-2009'
        WHEN Year BETWEEN 2010 AND 2025 THEN '2010-2025'
    END AS Historical_Period,

    COUNT(GDP_Growth) AS Available_Observations,

    COUNT(DISTINCT Country_Code) AS Countries,

    ROUND(AVG(GDP_Growth), 2) AS Average_GDP_Growth,

    ROUND(MIN(GDP_Growth), 2) AS Minimum_GDP_Growth,

    ROUND(MAX(GDP_Growth), 2) AS Maximum_GDP_Growth

FROM dbo.africa_economic_indicators
WHERE GDP_Growth IS NOT NULL
GROUP BY
    CASE
        WHEN Year BETWEEN 1960 AND 1979 THEN '1960-1979'
        WHEN Year BETWEEN 1980 AND 1999 THEN '1980-1999'
        WHEN Year BETWEEN 2000 AND 2009 THEN '2000-2009'
        WHEN Year BETWEEN 2010 AND 2025 THEN '2010-2025'
    END
ORDER BY Historical_Period;

-- GDP growth volatility by country
SELECT
    Country_Name,
    Country_Code,
    COUNT(GDP_Growth) AS Available_Years,
    ROUND(AVG(GDP_Growth), 2) AS Average_GDP_Growth,
    ROUND(STDEV(GDP_Growth), 2) AS GDP_Growth_Volatility
FROM dbo.africa_economic_indicators
GROUP BY Country_Name, Country_Code
HAVING COUNT(GDP_Growth) >= 40
ORDER BY STDEV(GDP_Growth) DESC;

-- stable economies
SELECT TOP 15
    Country_Name,
    Country_Code,
    COUNT(GDP_Growth) AS Available_Years,
    ROUND(AVG(GDP_Growth), 2) AS Average_GDP_Growth,
    ROUND(STDEV(GDP_Growth), 2) AS GDP_Growth_Volatility
FROM dbo.africa_economic_indicators
GROUP BY Country_Name, Country_Code
HAVING COUNT(GDP_Growth) >= 40
ORDER BY STDEV(GDP_Growth) ASC;

-- Compare country performance before and after 2000
SELECT
    Country_Name,
    Country_Code,

    ROUND(AVG(
        CASE WHEN Year BETWEEN 1960 AND 1999
        THEN GDP_Growth END
    ), 2) AS Average_Growth_Before_2000,

    ROUND(AVG(
        CASE WHEN Year BETWEEN 2000 AND 2025
        THEN GDP_Growth END
    ), 2) AS Average_Growth_From_2000,

    COUNT(CASE
        WHEN Year BETWEEN 1960 AND 1999
        THEN GDP_Growth END
    ) AS Observations_Before_2000,

    COUNT(CASE
        WHEN Year BETWEEN 2000 AND 2025
        THEN GDP_Growth END
    ) AS Observations_From_2000

FROM dbo.africa_economic_indicators
GROUP BY Country_Name, Country_Code
HAVING COUNT(GDP_Growth) >= 40
ORDER BY Country_Name;

--- Population Analysis
-- Population distribution across African countries

SELECT TOP 15
    Country_Name,
    Country_Code,
    Year,
    Population
FROM dbo.africa_economic_indicators
WHERE Year = 2025
ORDER BY Population DESC;


SELECT TOP 15
    Country_Name,
    Country_Code,
    Year,
    Population
FROM dbo.africa_economic_indicators
WHERE Year = 2025
ORDER BY Population ASC;

-- Population growth across Africa over time

SELECT
    Year,
    COUNT(Population) AS Reporting_Countries,
    SUM(Population) AS Total_Population,
    ROUND(AVG(Population), 0) AS Average_Country_Population
FROM dbo.africa_economic_indicators
GROUP BY Year
ORDER BY Year;

--- Population growth rates

SELECT
    Country_Name,
    Country_Code,

    MAX(CASE
        WHEN Year = 1960 THEN Population
    END) AS Population_1960,

    MAX(CASE
        WHEN Year = 2025 THEN Population
    END) AS Population_2025,

    ROUND(
        100.0 *
        (
            MAX(CASE WHEN Year = 2025 THEN Population END)
            -
            MAX(CASE WHEN Year = 1960 THEN Population END)
        )
        /
        NULLIF(
            MAX(CASE WHEN Year = 1960 THEN Population END),
            0
        ),
        2
    ) AS Population_Growth_Percentage

FROM dbo.africa_economic_indicators
GROUP BY
    Country_Name,
    Country_Code
ORDER BY Population_Growth_Percentage DESC;
-- population rankings

SELECT
    Country_Name,
    Country_Code,
    Population,
    RANK() OVER (
        ORDER BY Population DESC
    ) AS Population_Rank_1960
FROM dbo.africa_economic_indicators
WHERE Year = 1960
ORDER BY Population_Rank_1960;



SELECT
    Country_Name,
    Country_Code,
    Population,
    RANK() OVER (
        ORDER BY Population DESC
    ) AS Population_Rank_2025
FROM dbo.africa_economic_indicators
WHERE Year = 2025
ORDER BY Population_Rank_2025;

-- Countries with the largest absolute population increases

SELECT
    Country_Name,
    Country_Code,

    MAX(CASE
        WHEN Year = 1960 THEN Population
    END) AS Population_1960,

    MAX(CASE
        WHEN Year = 2025 THEN Population
    END) AS Population_2025,

    MAX(CASE
        WHEN Year = 2025 THEN Population
    END)
    -
    MAX(CASE
        WHEN Year = 1960 THEN Population
    END) AS Population_Increase

FROM dbo.africa_economic_indicators
GROUP BY Country_Name, Country_Code
ORDER BY Population_Increase DESC;

-- Population growth across historical periods

WITH Annual_Population AS
(
    SELECT
        Year,
        SUM(Population) AS Total_Population,

        CASE
            WHEN Year BETWEEN 1960 AND 1979 THEN '1960-1979'
            WHEN Year BETWEEN 1980 AND 1999 THEN '1980-1999'
            WHEN Year BETWEEN 2000 AND 2009 THEN '2000-2009'
            WHEN Year BETWEEN 2010 AND 2025 THEN '2010-2025'
        END AS Historical_Period

    FROM dbo.africa_economic_indicators
    GROUP BY Year
)

SELECT
    Historical_Period,

    MIN(Year) AS First_Year,
    MAX(Year) AS Last_Year,

    ROUND(AVG(Total_Population), 0)
        AS Average_Annual_Population,

    MAX(CASE
        WHEN Year = MIN_Year THEN Total_Population
    END) AS Period_Starting_Population,

    MAX(CASE
        WHEN Year = MAX_Year THEN Total_Population
    END) AS Period_Ending_Population

FROM
(
    SELECT
        *,
        MIN(Year) OVER (
            PARTITION BY Historical_Period
        ) AS MIN_Year,

        MAX(Year) OVER (
            PARTITION BY Historical_Period
        ) AS MAX_Year

    FROM Annual_Population
) AS Period_Data

GROUP BY Historical_Period
ORDER BY MIN(Year);

--- Domestic Credit Analysis
-- Domestic credit data coverage by country

SELECT
    Country_Name,
    Country_Code,

    COUNT(Domestic_Credit) AS Available_Observations,

    COUNT(*) AS Expected_Observations,

    ROUND(
        COUNT(Domestic_Credit) * 100.0 / COUNT(*),
        2
    ) AS Coverage_Percentage,

    MIN(Year) AS First_Available_Year,
    MAX(Year) AS Last_Available_Year

FROM dbo.africa_economic_indicators

GROUP BY Country_Name, Country_Code

HAVING COUNT(Domestic_Credit) > 0

ORDER BY Available_Observations DESC;

-- Domestic credit reporting trends by year

SELECT
    Year,

    COUNT(Domestic_Credit) AS Reporting_Countries,

    ROUND(
        COUNT(Domestic_Credit) * 100.0 / 54,
        2
    ) AS Coverage_Percentage,

    ROUND(
        AVG(Domestic_Credit),
        2
    ) AS Average_Domestic_Credit

FROM dbo.africa_economic_indicators

GROUP BY Year

ORDER BY Year;

-- Overall domestic credit statistics

SELECT
    COUNT(Domestic_Credit) AS Available_Observations,

    COUNT(DISTINCT Country_Code) AS Reporting_Countries,

    MIN(Domestic_Credit) AS Minimum_Domestic_Credit,

    MAX(Domestic_Credit) AS Maximum_Domestic_Credit,

    ROUND(AVG(Domestic_Credit), 2) AS Average_Domestic_Credit,

    ROUND(STDEV(Domestic_Credit), 2) AS Credit_Standard_Deviation,

    SUM(CASE
        WHEN Domestic_Credit = 0 THEN 1
        ELSE 0
    END) AS Zero_Observations

FROM dbo.africa_economic_indicators
WHERE Domestic_Credit IS NOT NULL;

-- Ranking countries by average domestic credit

SELECT TOP 10
    Country_Name,
    Country_Code,

    COUNT(Domestic_Credit) AS Available_Years,

    ROUND(AVG(Domestic_Credit), 2) AS Average_Domestic_Credit,

    ROUND(MIN(Domestic_Credit), 2) AS Minimum_Domestic_Credit,

    ROUND(MAX(Domestic_Credit), 2) AS Maximum_Domestic_Credit

FROM dbo.africa_economic_indicators

GROUP BY Country_Name, Country_Code

HAVING COUNT(Domestic_Credit) >= 10

ORDER BY AVG(Domestic_Credit) DESC;


SELECT TOP 10
    Country_Name,
    Country_Code,

    COUNT(Domestic_Credit) AS Available_Years,

    ROUND(AVG(Domestic_Credit), 2) AS Average_Domestic_Credit,

    ROUND(MIN(Domestic_Credit), 2) AS Minimum_Domestic_Credit,

    ROUND(MAX(Domestic_Credit), 2) AS Maximum_Domestic_Credit

FROM dbo.africa_economic_indicators

GROUP BY Country_Name, Country_Code

HAVING COUNT(Domestic_Credit) >= 10

ORDER BY AVG(Domestic_Credit) ASC;

-- highest and lowest domestic credit observations

SELECT TOP 10
    Country_Name,
    Country_Code,
    Year,
    Domestic_Credit

FROM dbo.africa_economic_indicators

WHERE Domestic_Credit IS NOT NULL

ORDER BY Domestic_Credit DESC;


SELECT TOP 10
    Country_Name,
    Country_Code,
    Year,
    Domestic_Credit

FROM dbo.africa_economic_indicators

WHERE Domestic_Credit IS NOT NULL

ORDER BY Domestic_Credit ASC;

-- domestic credit across historical periods

SELECT
    CASE
        WHEN Year BETWEEN 1960 AND 1979 THEN '1960-1979'
        WHEN Year BETWEEN 1980 AND 1999 THEN '1980-1999'
        WHEN Year BETWEEN 2000 AND 2009 THEN '2000-2009'
        WHEN Year BETWEEN 2010 AND 2025 THEN '2010-2025'
    END AS Historical_Period,

    COUNT(Domestic_Credit) AS Available_Observations,

    COUNT(DISTINCT CASE
        WHEN Domestic_Credit IS NOT NULL THEN Country_Code
    END) AS Reporting_Countries,

    ROUND(AVG(Domestic_Credit), 2) AS Average_Domestic_Credit,

    ROUND(MIN(Domestic_Credit), 2) AS Minimum_Domestic_Credit,

    ROUND(MAX(Domestic_Credit), 2) AS Maximum_Domestic_Credit

FROM dbo.africa_economic_indicators

GROUP BY
    CASE
        WHEN Year BETWEEN 1960 AND 1979 THEN '1960-1979'
        WHEN Year BETWEEN 1980 AND 1999 THEN '1980-1999'
        WHEN Year BETWEEN 2000 AND 2009 THEN '2000-2009'
        WHEN Year BETWEEN 2010 AND 2025 THEN '2010-2025'
    END

ORDER BY Historical_Period;

-- zero domestic credit observations

SELECT
    Country_Name,
    Country_Code,
    Year,
    Domestic_Credit,
    Domestic_Credit_Zero_Flag

FROM dbo.africa_economic_indicators

WHERE Domestic_Credit = 0

ORDER BY Country_Name, Year;


SELECT
    COUNT(Domestic_Credit) AS Total_Available_Observations,

    ROUND(
        AVG(Domestic_Credit),
        2
    ) AS Average_Including_Zeros,

    ROUND(
        AVG(CASE
            WHEN Domestic_Credit > 0
            THEN Domestic_Credit
        END),
        2
    ) AS Average_Excluding_Zeros

FROM dbo.africa_economic_indicators

WHERE Domestic_Credit IS NOT NULL;