# Excel part

I used Excel to look at the cleaned CSV by hand and to cross-check two numbers from SQL. I did not build the main analysis in Excel.

## Inspect
1. Open `data/cleaned/superstore_us_clean.csv`. If Postal Code shows 4 digits for some rows, that's Excel stripping zeros: import via Data > From Text/CSV and set that column to Text.
2. Ctrl+T to make it a table. Filter Order ID to one order that appears more than once and look at how the lines differ.
3. Sort Profit ascending to see the biggest losses.

## PivotTables (Insert > PivotTable)
1. **Sales and profit by category and sub-category.** Rows: Category > Sub-Category. Values: Sum of Sales, Sum of Profit. Add a calculated field `Margin = Profit / Sales`. Compare with SQL file 04, Q2.
2. **Sales by year and quarter.** Rows: Order Year, Order Quarter. Values: Sum of Sales. Show Values As > % of Row Total to see seasonality. Q4 should be about 38%.
3. **Discount effect.** Add a helper column `Discount Band` to the table (formula below), then rows = Discount Band, values = Sum of Sales, Sum of Profit. The >50% band should be hugely negative.
4. Slicers on the pivots for Region, Segment, Ship Mode.

Helper column (put in the table, change `[@Discount]` if your column is named differently):

```
=IFS([@Discount]=0,"0%", [@Discount]<=0.1,"1-10%", [@Discount]<=0.2,"11-20%", [@Discount]<=0.3,"21-30%", [@Discount]<=0.5,"31-50%", TRUE,">50%")
```

## XLOOKUP
Make a second sheet with a list of customer IDs and use XLOOKUP to pull data from the RFM file (`rfm_customers.csv`, opened as a second sheet called RFM):

```
=XLOOKUP(A2, RFM!A:A, RFM!J:J, "not found")
```
(A2 = a Customer ID, RFM!A:A = the Customer ID column in the RFM sheet, RFM!J:J = the segment column. Check the letters against your sheet.)

Second use: look up a state's total profit from a small summary table.

```
=XLOOKUP("Texas", StateSummary[State], StateSummary[Profit])
```
