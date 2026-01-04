# Global-benchmarking-and-performance-diagnostics

🧠 Project Overview

This project demonstrates an end-to-end financial benchmarking framework built entirely in SQL, simulating how consulting and private equity teams analyze company performance against industry peers.

The model:

Normalizes raw financial data

Derives profitability and efficiency KPIs

Builds industry benchmarks using statistical percentiles

Quantifies margin gaps and EBITDA upside opportunities

The output is designed to plug directly into Power BI / Tableau for decision-ready dashboards.

🎯 Objectives

Convert raw financial data into an analytics-ready relational model

Create reusable KPI views for profitability and efficiency analysis

Generate industry benchmarks (P25 / P50 / P75)

Identify underperformers vs peers

Estimate EBITDA improvement potential using gap-to-median logic

🗂️ Data Model & Architecture
1️⃣ Staging Layer

staging_financials

Raw company-level financials

Multiple years per company

Includes revenue, margins, EBITDA, net income, and employee count

2️⃣ Normalized Core Tables

companies

Company master data

One row per company per industry

income_statement

Yearly financials

Linked to companies via foreign key

Eliminates redundancy and improves data integrity

3️⃣ Analytics & KPI Layer (Views)
📌 derived_kpis

Company-level averages:

Average revenue

Gross margin

EBITDA margin

Net margin

Revenue per employee

📌 industry_benchmarks

Industry-level benchmarks using statistical percentiles:

P25 EBITDA margin

Median (P50) EBITDA margin

P75 EBITDA margin

Percentiles are calculated using NTILE(), ensuring accurate benchmarking even with small peer groups.

📌 margin_gap_analysis

Identifies value creation opportunities:

Company vs industry median comparison

Margin gap calculation

Estimated EBITDA upside

📌 performance_quartiles

Classifies companies into performance quartiles within each industry using NTILE(4):

Top performers

Mid performers

Bottom performers
**
🧮 Key Business Questions Answered**

Which companies are underperforming vs industry median?

How large is the margin improvement opportunity?

Who are the best-in-class performers in each industry?

What is the EBITDA upside if a company closes its margin gap?

How do industries compare on profitability distribution?

🛠️ Tools & Technologies

SQL (MySQL 8+)

Window functions (NTILE, PERCENTILE_CONT)

Relational modeling & normalization

KPI framework design

Benchmarking & value bridge logic

📈 Dashboard-Ready Outputs

This project is designed to integrate seamlessly with Power BI:

Suggested visuals:

EBITDA Margin vs Industry Median

Gap-to-Median Bar Chart

EBITDA Upside Waterfall

Best vs Worst Performers Table

Industry Benchmark Distribution

🧑‍💼 Use Cases

Consulting / Commercial Due Diligence (CDD)

Private Equity value creation

Corporate strategy & performance benchmarking

Finance analytics portfolio projects

🚀 How to Run

Create database:

CREATE DATABASE benchmarking_db;
USE benchmarking_db;


Run SQL scripts in order:

Table creation

Data insertion

KPI & benchmark views

Query final views:

SELECT * FROM margin_gap_analysis;
SELECT * FROM industry_benchmarks;

📌 Future Enhancements

Add ROIC and working capital KPIs

Introduce time-series trend analysis

Integrate cost-side benchmarking

Automate dashboard refresh with Power BI

🔖 Author

Ishita Jain
Aspiring Strategy & Analytics Professional
SQL | Power BI | Financial Benchmarking | Due Diligence
