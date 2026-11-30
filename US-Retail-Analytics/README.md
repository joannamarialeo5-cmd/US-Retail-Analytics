# US Retail Sales, Profitability & Customer Analytics

I wanted a project that goes from a messy raw file to a decision-ready answer, using the tools a junior data analyst is expected to use: Python for cleaning, MySQL for analysis, Excel for checking, and Power BI for the dashboard.

The question behind it: **where does this retailer make money, where does it lose it, and who are its customers?**

## What's in here

| Part | What I did |
|---|---|
| Cleaning (Python) | Fixed mixed date formats, checked IDs and duplicates, saved a MySQL-ready file |
| SQL (MySQL 8) | Split the flat file into 3 tables, then wrote queries from basic to window functions, plus RFM |
| EDA (Python) | Nine charts, each tied to one question |
| Customer segmentation | RFM scoring in Python and SQL |
| Dashboard (Power BI) | 4 pages, DAX measures in `powerbi/measures.md` |
| Excel | PivotTables and XLOOKUP used to cross-check SQL results |

## Data

- **Source:** the Superstore sales dataset (Tableau's well-known sample data), from the public mirror at
  `github.com/pplonski/datasets-for-start/superstore-sales/superstore_dataset2011-2015.csv`.
  It covers many countries, so I kept only `Country == "United States"`: **9,994 order lines, 5,009 orders, 793 customers**, 4 Jan 2011 to 31 Dec 2014.
- It is a **sample retail dataset**, not real company data and not clearly online-only, so I describe it as US retail, not e-commerce.
- If you use the Kaggle "Superstore Dataset – Final" instead, column names are close but the numbers will be different; rerun the notebooks and update the figures.

Columns kept: Row ID, Order ID, Order Date, Ship Date, Ship Mode, Customer ID, Customer Name, Segment, City, State, Postal Code, Region, Product ID, Category, Sub-Category, Product Name, Sales, Quantity, Discount, Profit. I added Ship Days, Order Year, Order Month, Order Quarter.

One row is an **order line**, not an order. Orders and customers are always counted with `COUNT(DISTINCT ...)`.

## Data cleaning

The full reasoning is in `notebooks/01_data_cleaning.ipynb`. The short version:

1. The file needs `latin1` encoding to load.
2. Dates are stored as text in **two different formats** mixed together (`19-07-2011` and `1/2/2011`). Reading them with one format silently dropped about 60% of them. Both are day-first. I first parsed the slash dates as month-first and got 1,781 orders shipping before they were ordered; switching to day-first gave ship times of 0 to 7 days, in line with each ship mode, so I kept that.
3. No missing values and no duplicate rows in the US data. Negative profit values are real losses, not errors.
4. Postal codes are stored as 5-character text to keep leading zeros.
5. Product ID is not a clean key: 32 IDs map to two names. So I group products by name.
6. I dropped columns that are constant for US rows (Country, Market) or not part of this project (Shipping Cost, Order Priority).

## SQL

Run `sql/00_setup.sql` first. It loads the CSV into a staging table and builds `customers`, `orders` and `order_items`, then checks the row counts and sales total match.

| File | Covers |
|---|---|
| `01_basic_analysis.sql` | SELECT, WHERE, GROUP BY, ORDER BY, DISTINCT, LIMIT, CASE |
| `02_sales_analysis.sql` | JOINs, date functions, CTEs, LAG, running totals, month-over-month and year-over-year |
| `03_customer_analysis.sql` | Segments, top customers, order-frequency distribution, LEFT JOIN, RFM with NTILE |
| `04_product_analysis.sql` | Category and product profit, loss-makers, subqueries, discount bands |
| `05_regional_analysis.sql` | Regions, states, segment x region, shipping time |
| `06_advanced_sql.sql` | RANK / DENSE_RANK / ROW_NUMBER, top-N per group, moving average, LAG/LEAD, quintiles |

All queries were run on MySQL 8.0 and the totals agree with Python.

## Python analysis

- `01_data_cleaning.ipynb` - cleaning, as above
- `02_exploratory_data_analysis.ipynb` - distributions, sales trend and seasonality, category profit, discount vs profit, correlation, regions and states, customers, shipping
- `03_customer_segmentation.ipynb` - RFM scoring and segments, saved to `data/cleaned/rfm_customers.csv` for Power BI

## Key findings

Full write-up with numbers: `reports/business_insights.md`.

- Sales $2.30M, profit $286K, margin 12.5%, 5,009 orders, average order $458.61.
- Q4 is 38% of sales. Sept + Nov + Dec is 43%.
- **Furniture is 32% of sales but only 6% of profit** (2.5% margin). Tables and Bookcases lose money.
- **Discounts above 20% almost always lose money.** Lines discounted over 20% lost about $135K combined; lines with no discount ran at a 29.5% margin.
- Ten of 49 states lose money, led by Texas (-$25.7K). Those states average a 33.6% discount, versus 4.2% in the rest.
- The top 20% of customers give 48% of sales. Champions + Loyal customers (26% of the base) bring 47% of sales. 21 high-value customers had gone quiet for over a year.
- Shipping time depends on ship mode (Same Day about 0 days, Standard about 5), not on region.

## Dashboard

Built in Power BI Desktop from the cleaned CSV and the RFM file. Model, relationships, DAX and page layouts are in `powerbi/measures.md`. Screenshots go in `powerbi/dashboard_screenshots/`.

<!-- Add your screenshots here once you've built the dashboard:
![Executive overview](powerbi/dashboard_screenshots/01_overview.png)
-->

## How to run it

1. Install Python 3.10+ and run `pip install -r requirements.txt`.
2. Put the raw CSV in `data/raw/` (the notebooks expect the name `global.csv`; change the `RAW` path if yours is different).
3. Run the notebooks in order, 01 to 03. They write the cleaned files and the charts.
4. Install MySQL 8 and run `sql/00_setup.sql`, then the others in order. If `LOAD DATA LOCAL INFILE` is blocked, use Workbench's Table Data Import Wizard on `data/cleaned/superstore_us_clean.csv`.
5. Open Power BI Desktop and follow `powerbi/measures.md`.

## Limitations

- Sample data, so the findings show how I'd analyse a business, not real decisions about a real company.
- Four years only, and no cost, price or inventory columns. I can see profit but not what drives it.
- No returns, customer demographics, marketing or web data, so I can't say anything about online behaviour or acquisition.
- No promised delivery date, so "shipping time" is order-to-ship, not delay.
- RFM groups customers by past behaviour. The data has no churn or retention label, so "At risk" and "Lapsed" are not proof anyone left.
- Discount and profit move together strongly, but this is an association. I did not control for product, state or customer.
- The analysis date for recency is the day after the last order in the data (1 Jan 2015), not today.

## Tools

Python (pandas, NumPy, Matplotlib, seaborn), MySQL 8, Excel, Power BI, Jupyter, Git/GitHub.
