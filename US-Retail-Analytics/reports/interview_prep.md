# Interview prep

Say these in your own words. If an answer here doesn't sound like you, change it. Every number below comes from the project; check it against your own run before you say it out loud.

## Resume bullets (and what backs each one)

1. *Cleaned and modelled 9,994 order lines of US retail data in Python and MySQL, fixing mixed date formats and splitting a flat file into customer, order and order-item tables.*
   Backed by: notebook 01, `00_setup.sql`.
2. *Wrote 40+ SQL queries (CTEs, window functions, joins, subqueries) to analyse sales, profit, customers and shipping.*
   Count them before you keep this bullet. The six analysis files hold a bit over 40 numbered queries; if your count is lower, change the number.
3. *Found that discounts over 20% were linked to losses on 90%+ of order lines, and that Furniture made 32% of sales but 6% of profit.*
   Backed by: `04_product_analysis.sql` Q7, notebook 02.
4. *Segmented 793 customers with RFM scoring; identified 21 high-value customers who had gone quiet for over a year.*
   Backed by: notebook 03.
5. *Built a 4-page Power BI dashboard with DAX measures (YoY, margin, order-level averages) and slicers.*
   Only use this once you have built it. The measures are in `powerbi/measures.md`.

## The 12 questions

**1. Explain your project in 60 seconds.**
"I analysed four years of US retail sales data, about 10,000 order lines and 5,000 orders. I cleaned it in Python, built a small database in MySQL and wrote queries on sales, products, regions and customers, then built a Power BI dashboard on top. Over the four years the business sold about $2.3M with a 12.5% margin. The main finding was that discounts above 20% almost always lose money, Furniture earns very little profit for its size, and ten states lose money, led by Texas. I also segmented the customers with RFM and found a list of valuable customers who had stopped buying."

**2. Why this dataset?**
It's a recognised sample dataset with sales, profit, discount, customers and dates, so I could practise the whole workflow and every number can be checked. I'm upfront that it's sample data and that it isn't clearly online-only, so I call it US retail rather than e-commerce.

**3. What business problem were you solving?**
Where the business makes money, where it loses it, and who the valuable customers are.

**4. What data cleaning challenges did you face?**
Dates. They were text in two formats at once (`19-07-2011` and `1/2/2011`). One format parsed only about 40% of the rows. Then I had to decide whether the slash dates were day-first or month-first. Month-first gave 1,781 orders shipping before they were ordered. Day-first gave ship times of 0 to 7 days that matched the ship mode (Same Day about 0, Standard 4 to 7), so that's what I used. Smaller ones: encoding, postal codes losing leading zeros, and Product ID mapping to two names in 32 cases.

**5. Which SQL joins did you use and why?**
INNER JOIN from `order_items` to `orders` (every line has an order) and from `orders` to `customers`. A LEFT JOIN from `customers` to `orders` to check for customers with no orders; there were none, but that's the correct join for the question.

**6. Where did you use CTEs and window functions?**
CTEs: yearly and monthly sales, the RFM build in steps. LAG: growth vs previous year/month and days between a customer's orders. SUM() OVER: running totals and share of total. RANK/DENSE_RANK/ROW_NUMBER: top 3 products per category, best customer per segment. NTILE: RFM scores and customer quintiles. Moving average with a ROWS frame.

**7. How did you do the RFM analysis?**
Recency = days from the customer's last order to a fixed analysis date (the day after the last order in the data, 1 Jan 2015). Frequency = distinct orders. Monetary = total sales. I split each into 5 groups with NTILE (SQL) or qcut (Python), 5 = best, and used rules to name segments, like Champions when R, F and M are all 4 or 5. Segment rules are my own, not a standard. And RFM describes behaviour; it doesn't prove retention.

**8. What KPIs did you create?**
Total sales, total profit, profit margin %, total orders, unique customers, average order value, orders per customer, average discount, loss-making line %, average ship days, YoY sales growth.

**9. How did you use DAX?**
Measures such as `Total Sales`, `Profit Margin %` with DIVIDE, `Total Orders` with DISTINCTCOUNT, `Sales YoY %` with CALCULATE and SAMEPERIODLASTYEAR, and `Avg Ship Days` with AVERAGEX over distinct orders so multi-line orders aren't counted twice. A calculated column for discount bands.

**10. Most important insights?**
Discounts over 20% lose money on about 92 to 100% of lines and cost about $135K in total. Furniture is 32% of sales and 6% of profit. Q4 is 38% of sales. Ten states lose money, and they discount heavily (33.6% on average vs 4.2% elsewhere). The top 20% of customers give 48% of sales.

**11. Limitations?**
Sample data, four years, no cost data, no returns, no promised delivery date (so "shipping time", not "delay"), and discount vs profit is an association. RFM is behaviour, not churn.

**12. What would you improve?**
Add cost data to test whether discounting causes losses or just hits low-margin products; compare states after controlling for product mix; test the discount effect with a cleaner method; add cohorts for customers; write the SQL as views the dashboard reads directly.

## Questions an interviewer could ask about the work

### SQL
1. Why does `COUNT(*)` give the wrong number of orders? *(One row is an order line; use COUNT(DISTINCT order_id).)*
2. Difference between WHERE and HAVING? Show where you used HAVING. *(States with negative profit: `HAVING SUM(profit) < 0`.)*
3. RANK vs DENSE_RANK vs ROW_NUMBER. Show it on your data. *(`06_advanced_sql.sql` Q2: customers with the same order count.)*
4. How do you get the top 3 products per category? *(RANK with PARTITION BY in a CTE, then filter.)*
5. What does `LAG(sales, 12)` do and when does it break? *(12 rows back; breaks if a month is missing.)*
6. Why `LEFT JOIN` for "customers with no orders"? What does `WHERE o.order_id IS NULL` do?
7. What's the difference between a CTE and a subquery? When did you pick each?
8. How does NTILE(5) split 793 customers? *(Buckets of 159, 159, 159, 158, 158.)*
9. Why did you add `customer_id` to the NTILE ordering? *(Make ties deterministic so Python and SQL give the same result.)*
10. Write a query for the % of sales each category contributes. *(`SUM(sales) / SUM(SUM(sales)) OVER ()`.)*
11. How would you find customers whose order count is above the average?
12. Why did you split the flat table into three tables? What's a primary key and a foreign key here?

### Python
1. Why `encoding="latin1"`?
2. How did you handle two date formats in one column? What's `errors="coerce"` and why didn't you just use it?
3. Why `nunique()` for orders?
4. Difference between `.loc` and boolean filtering; why `.copy()` after filtering?
5. What does `groupby().agg()` with named aggregation do? Show your RFM build.
6. Why `rank(method="first")` before `qcut`? *(Duplicate values make qcut fail with duplicate bin edges.)*
7. Why plot sales on a log scale?
8. What does a correlation of -0.22 between discount and profit mean, and why is the bin analysis more useful? *(Relationship is non-linear: fine up to 20%, then losses.)*
9. Why drop rows vs keep negative profit? *(Negative profit is a real loss, not an error.)*
10. Mean vs median of Sales: why are they so different? *(Skew: mean 230, median 54.)*

### Power BI / DAX
1. Measure vs calculated column?
2. Why a separate date table, and why mark it as a date table?
3. What does `CALCULATE` do? What does `ALL` do?
4. Why `DISTINCTCOUNT` and not `COUNT`?
5. Why is `Avg Ship Days` built with `AVERAGEX` over order IDs?
6. Explain your relationships: which side is "one", and what direction filters flow.
7. How would you show the top 10 products?

## Traps to avoid in interviews
- Don't say "e-commerce". Say "US retail".
- Don't say discounts *cause* losses. Say they're strongly associated and that you'd want cost data to confirm.
- Don't say customers "churned". Say "haven't ordered in the last year".
- Don't claim a number you haven't re-checked in your own run.
