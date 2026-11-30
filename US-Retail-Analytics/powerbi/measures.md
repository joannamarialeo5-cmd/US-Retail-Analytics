# Power BI: model, DAX measures and page layouts

Build this in Power BI Desktop (Windows). I can't produce a .pbix file from here, so these are the exact steps and formulas.

## 1. Import

1. Home > Get data > Text/CSV > `data/cleaned/superstore_us_clean.csv` > Transform Data.
2. In Power Query set types: Order Date, Ship Date = Date. Postal Code = **Text** (otherwise leading zeros vanish). Sales, Profit = Fixed decimal or Decimal. Discount = Decimal. Quantity, Ship Days, Order Year/Month/Quarter = Whole number.
3. Rename the query to `Orders`. Close & Apply.
4. Import `data/cleaned/rfm_customers.csv` the same way. Name it `RFM`. Customer ID = Text.

## 2. Date table (needed for YoY and YTD)

Modeling > New table:

```DAX
Date =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2011, 1, 1 ), DATE ( 2014, 12, 31 ) ),
    "Year", YEAR ( [Date] ),
    "Quarter", "Q" & QUARTER ( [Date] ),
    "Month No", MONTH ( [Date] ),
    "Month", FORMAT ( [Date], "MMM" )
)
```

Select the `Month` column > Column tools > Sort by column > `Month No`. Then right-click the `Date` table > Mark as date table > `Date` column.

## 3. Relationships (Model view)

| From (one side) | To (many side) | Direction |
|---|---|---|
| `Date[Date]` | `Orders[Order Date]` | Single |
| `RFM[Customer ID]` | `Orders[Customer ID]` | Single |

Why this way: a slicer on the RFM segment filters `RFM`, which then filters `Orders` through Customer ID. One row per customer on the one side keeps the relationship valid.

Hide the `Date` key columns you don't want in slicers. Don't create a relationship on Ship Date unless you build a second date table.

## 4. Calculated columns on `Orders`

```DAX
Discount Band =
SWITCH (
    TRUE (),
    Orders[Discount] = 0,    "0%",
    Orders[Discount] <= 0.1, "1-10%",
    Orders[Discount] <= 0.2, "11-20%",
    Orders[Discount] <= 0.3, "21-30%",
    Orders[Discount] <= 0.5, "31-50%",
    ">50%"
)

Discount Band Sort =
SWITCH (
    TRUE (),
    Orders[Discount] = 0,    1,
    Orders[Discount] <= 0.1, 2,
    Orders[Discount] <= 0.2, 3,
    Orders[Discount] <= 0.3, 4,
    Orders[Discount] <= 0.5, 5,
    6
)

Ship Mode Sort =
SWITCH ( Orders[Ship Mode], "Same Day", 1, "First Class", 2, "Second Class", 3, 4 )
```

Set `Discount Band` to sort by `Discount Band Sort`, and `Ship Mode` to sort by `Ship Mode Sort`.

A calculated column is worked out row by row when the data loads. A measure is worked out when a visual asks for it, using whatever filters are active. That's the main difference, and it's a common interview question.

## 5. Measures

Create a blank table called `_Measures` (Enter data) and put them there, or just put them on `Orders`.

```DAX
Total Sales      = SUM ( Orders[Sales] )
Total Profit     = SUM ( Orders[Profit] )
Profit Margin %  = DIVIDE ( [Total Profit], [Total Sales] )
Total Orders     = DISTINCTCOUNT ( Orders[Order ID] )
Unique Customers = DISTINCTCOUNT ( Orders[Customer ID] )
Avg Order Value  = DIVIDE ( [Total Sales], [Total Orders] )
Orders per Customer = DIVIDE ( [Total Orders], [Unique Customers] )
Avg Discount     = AVERAGE ( Orders[Discount] )
```

Why `DISTINCTCOUNT` and not `COUNT`: one row is an order *line*. Counting rows would count lines, not orders.

`DIVIDE(a, b)` returns blank instead of an error when b is 0.

```DAX
Sales LY    = CALCULATE ( [Total Sales], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )
Sales YoY % = DIVIDE ( [Total Sales] - [Sales LY], [Sales LY] )
Sales YTD   = TOTALYTD ( [Total Sales], 'Date'[Date] )
Profit LY   = CALCULATE ( [Total Profit], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )
```

`CALCULATE` changes the filter context. Here it shifts the dates back a year, so the same visual shows this year's and last year's number side by side. 2011 will show blank for YoY because there is no 2010 in the data.

```DAX
Loss-making Lines % =
DIVIDE (
    CALCULATE ( COUNTROWS ( Orders ), Orders[Profit] < 0 ),
    COUNTROWS ( Orders )
)

Avg Ship Days =
AVERAGEX (
    VALUES ( Orders[Order ID] ),
    CALCULATE ( MAX ( Orders[Ship Days] ) )
)
```

`Avg Ship Days` averages once per **order**, not once per line. Orders with many lines would otherwise count more than once. `VALUES` gives the list of order IDs currently in filter context, and `AVERAGEX` walks that list.

```DAX
RFM Customers = DISTINCTCOUNT ( RFM[Customer ID] )

% of Sales =
DIVIDE ( [Total Sales], CALCULATE ( [Total Sales], ALL ( Orders ) ) )

Sales vs Profit Label = FORMAT ( [Total Sales], "$#,0" ) & " sales / " & FORMAT ( [Total Profit], "$#,0" ) & " profit"
```

`ALL(Orders)` removes every filter on the table, so the denominator is total sales whatever is selected. Careful: with slicers on, `% of Sales` is a share of the *whole dataset*, not of the filtered view. That's usually what you want for "share of total", but know the difference.

## 6. Page layouts

Canvas: 16:9, a light grey page background, white cards, one accent colour (a dark blue) and red only for losses. Keep fonts simple (Segoe UI).

### Slicers (same row on every page; View > Sync slicers)
Order Date (between slicer, uses `Date[Date]`), Region, Category, Segment, Ship Mode.

### Page 1: Executive Overview
- 5 cards: Total Sales, Total Profit, Total Orders, Unique Customers, Avg Order Value (add Profit Margin % as a small subtitle)
- Line chart: `Date[Year]` + `Date[Month]` on axis, `Total Sales` as values (monthly trend). Add `Total Profit` as a second line.
- Clustered column: Year vs Total Sales with Sales YoY % in the tooltip
- Clustered column: Category, `Total Sales` and `Total Profit` side by side

### Page 2: Product Performance
- Clustered bar: Sales by Category
- Bar: Profit by Sub-Category, sorted descending. Conditional formatting > Bar colour > rules: negative = red
- Table with Top 10 products: put `Product Name` and `Total Profit`, Filters pane > Product Name > Top N > Top 10 by `Total Profit`
- Table with bottom 10: same, Bottom 10
- Column chart: `Discount Band` on axis, `Profit Margin %` as values. This is the strongest chart in the report, so make it big
- Scatter: Sub-Category as detail, `Avg Discount` on X, `Profit Margin %` on Y, `Total Sales` as size

### Page 3: Customer Analytics
- Bar: Sales by Segment (Consumer / Corporate / Home Office)
- Bar: `RFM[segment]` vs `RFM Customers`
- Bar: `RFM[segment]` vs `Total Sales`
- Table: Customer Name, `Total Orders`, `Total Sales`, `Total Profit`, top 10 by Sales
- Scatter: `RFM[recency]` X, `RFM[frequency]` Y, size = `RFM[monetary]`, legend = `RFM[segment]`

### Page 4: Regional and Shipping
- Filled map (state): Location = `Orders[State]`, Color saturation = `Profit Margin %` or `Total Profit` (diverging: red-white-blue). If the map shows wrong places, set Data category = State or Province for the State column.
- Column: Sales and Profit by Region
- Bar: top/bottom 10 states by profit (Top N filter)
- Donut or bar: Orders by Ship Mode
- Bar: `Avg Ship Days` by Ship Mode
- Matrix: Region x Ship Mode, values = `Total Orders`

### Interaction
- Edit interactions (Format > Edit interactions) so that clicking a bar filters the other charts but not the KPI cards if that reads better.
- Add a Bookmark + button "Reset filters" on each page.
- Tooltips: add `Profit Margin %` and `Total Orders` to every chart's tooltip.

## 7. Check your numbers

With no slicers selected the cards should show: Total Sales **2,297,201**, Total Profit **286,397**, Total Orders **5,009**, Unique Customers **793**, Avg Order Value **458.61**, Profit Margin **12.5%**. If they don't, a data type or a join is wrong. These are the same totals as the SQL and Python work.
