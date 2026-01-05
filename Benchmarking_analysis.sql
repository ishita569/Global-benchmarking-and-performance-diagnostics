use benchmarking_db;
/*Create an initial financial table*/
CREATE TABLE staging_financials (
  year INT,
  company VARCHAR(100),
  industry VARCHAR(100),
  market_cap DECIMAL(18,2),
  revenue DECIMAL(18,2),
  gross_profit DECIMAL(18,2),
  net_income DECIMAL(18,2),
  ebitda DECIMAL(18,2),
  number_of_employees INT
);
/* Create a sub table to store key company data*/
CREATE TABLE companies (
  company_id INT AUTO_INCREMENT PRIMARY KEY,
  company_name VARCHAR(50),
  industry VARCHAR(50)
);
/*Insert data from the financial table to the company table*/
INSERT INTO companies (company_name, industry) SELECT DISTINCT company, industry FROM staging_financials;

/*Creating income statement table to store key financial data*/
CREATE TABLE income_statement ( company_id INT, year INT, revenue DECIMAL(15,2), gross_profit DECIMAL(15,2), ebitda DECIMAL(15,2),
  net_income DECIMAL(15,2), employees INT, 
  PRIMARY KEY (company_id, year), FOREIGN KEY (company_id) REFERENCES companies(company_id)
);
/*Inserting distinct company values in the income table from company and financial table using joins*/
INSERT INTO income_statement
SELECT c.company_id, s.year, s.revenue, s.gross_profit, s.ebitda, s.net_income, s.number_of_employees 
FROM staging_financials s
JOIN companies c ON s.company = c.company_name AND s.industry = c.industry;
/*All the raw data has been normalized. The goal was to reduce redundancy and improve data integrity.*/
/*Deriving key financial ratios and storing it in views to make KPI frameworks*/

CREATE VIEW derived_kpis AS
SELECT
  company_id,
  AVG(revenue) AS avg_revenue,
  AVG(gross_profit / NULLIF(revenue,0)) AS avg_gross_margin,
  AVG(ebitda / NULLIF(revenue,0)) AS avg_ebitda_margin,
  AVG(net_income / NULLIF(revenue,0)) AS avg_net_margin,
  AVG(revenue / NULLIF(employees,0)) AS avg_revenue_per_employee
FROM income_statement
GROUP BY company_id;

/*Creating benchmarks using the derived KPIs views

We have calculated lower quartile, median and upper quartile based on industries for different companies
and stored it in a view industry benchmarks*/
/*I am first creating the 4 quartiles using NTILE() for different industries*/
CREATE VIEW industry_quartiles AS
SELECT
  c.industry,
  dk.avg_ebitda_margin AS ebitda_margin,
  NTILE(4) OVER (
    PARTITION BY c.industry
    ORDER BY dk.avg_ebitda_margin DESC
  ) AS quartile
FROM derived_kpis dk
JOIN companies c
  ON dk.company_id = c.company_id
WHERE dk.avg_ebitda_margin IS NOT NULL;

/*Creating the industry benchmark view by storing the quartile values in different percentile range*/
CREATE VIEW industry_benchmarks AS
SELECT
  industry,
  AVG(CASE WHEN quartile = 4 THEN ebitda_margin END) AS p25_ebitda_margin,
  AVG(CASE WHEN quartile IN (2,3) THEN ebitda_margin END) AS p50_ebitda_margin,
  AVG(CASE WHEN quartile = 1 THEN ebitda_margin END) AS p75_ebitda_margin
FROM industry_quartiles
GROUP BY industry;

/*Gap-to-Median & Margin Improvement Analysis*/
CREATE VIEW margin_gap_analysis AS
SELECT
  c.company_name,
  c.industry,
  dk.avg_revenue,
  dk.avg_ebitda_margin,
  ib.p50_ebitda_margin,
  (ib.p50_ebitda_margin - dk.avg_ebitda_margin) AS margin_gap,
  dk.avg_revenue * (ib.p50_ebitda_margin - dk.avg_ebitda_margin) AS ebitda_upside
FROM derived_kpis dk
JOIN companies c
  ON dk.company_id = c.company_id
JOIN industry_benchmarks ib
  ON c.industry = ib.industry;

/*Best vs Worst Performers*/
 CREATE VIEW performance_quartiles AS
SELECT c.company_name, c.industry, dk.avg_ebitda_margin,
  NTILE(4) OVER (
    PARTITION BY c.industry ORDER BY dk.avg_ebitda_margin DESC
  ) AS performance_quartile
FROM derived_kpis dk JOIN companies c ON dk.company_id = c.company_id;

select * from derived_kpis;
select * from industry_benchmarks;
select * from industry_quartiles;
select * from margin_gap_analysis;
select * from performance_quartiles;








  




















