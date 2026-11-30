# Business insights

All numbers come from the cleaned data (9,994 order lines, 5,009 orders, 793 customers, 4 Jan 2011 to 31 Dec 2014) and match across SQL, Python and Power BI. Dollar figures are rounded.

## The headline
Sales of about $2.30M and profit of about $286K, a margin of 12.5%. The average order is $458.61. Customers place about 6.3 orders each over the four years.

## 1. Sales grew, with a flat 2012 and strong seasonality
- Sales by year: $484K (2011), $471K (2012), $608K (2013), $734K (2014). 2012 was down 2.8%; 2013 was up 29.3% and 2014 up 20.6%.
- Profit margin rose from 10.2% in 2011 to about 13% in 2012 to 2014, so growth was not bought by cutting margin.
- Q4 alone brings 38.2% of sales and Q1 only 15.4%. September, November and December together are 43.1% of all sales. February is the weakest month ($60K over four years) and November the strongest ($349K).
- What to do with it: stock, staffing and campaigns should be planned around September to December. Q1 is where promotions would have the most room to lift volume.

## 2. Furniture sells a lot and earns almost nothing
- By category: Technology $836K sales / $145K profit (17.4% margin), Office Supplies $719K / $122K (17.0%), Furniture $742K / $18K (2.5%).
- Furniture is 32% of sales but only 6% of profit.
- Within it, Tables lose $17.7K (margin -8.6%) and Bookcases lose $3.5K. Office Supplies has one money-losing sub-category too: Supplies (-$1.2K).
- Best sub-categories by profit: Copiers $55.6K (37.2% margin), Phones $44.5K, Accessories $41.9K, Paper $34.1K, Binders $30.2K.
- One product stands out: the Canon imageCLASS 2200 copier made $25.2K profit, the single biggest product contribution in the data.
- 299 products lose money overall, combining for about -$77K.

## 3. Heavy discounting is where the losses are
This is the most important finding in the project.

| Discount | Order lines | Margin | Lines losing money |
|---|---|---|---|
| None | 4,798 | 29.5% | 0.0% |
| 1-10% | 94 | 16.6% | 4.3% |
| 11-20% | 3,709 | 11.6% | 14.0% |
| 21-30% | 227 | -10.0% | 91.6% |
| 31-50% | 310 | -24.8% | 91.6% |
| Over 50% | 856 | -119.2% | 100.0% |

- Above 20% discount, almost every line loses money. The 1,393 lines discounted over 20% lost about $135K in total. That is roughly half of the whole company's profit, so a hypothetical where those lines just broke even would put profit near $420K. This is an illustration, not a forecast: it assumes the same sales would have happened at a higher price, which we can't know.
- Overall 1,871 lines (18.7%) lose money, adding up to -$156K.
- Discounts come in a small set of fixed levels, and 0% and 20% cover about 85% of lines.
- The most heavily discounted sub-categories are Binders (37% average), Machines (31%), Tables (26%) and Bookcases (21%). Tables and Bookcases are two of the three loss-making sub-categories. Share of lines above 20% discount: Tables 55%, Machines 46%, Binders 40%.
- Caution: this is a strong association, not proof of cause. Discounted lines also sit in particular products and states, and the data has no cost column to test whether the product would have been unprofitable anyway. Correlation between discount and profit is -0.22; sales size (0.48) is a stronger correlate of profit.

## 4. Regions: the West leads, the Central region is weak, and 10 states lose money
- Sales: West $725K, East $679K, Central $501K, South $392K.
- Margin: West 14.9%, East 13.5%, South 11.9%, Central 7.9%. Central has more sales than South but makes less profit ($39.7K vs $46.7K).
- Top states by sales: California $458K, New York $311K, Texas $170K, Washington $139K, Pennsylvania $117K.
- Ten of 49 states lose money. The worst: Texas -$25.7K, Ohio -$17.0K, Pennsylvania -$15.6K, Illinois -$12.6K, North Carolina -$7.5K.
- Texas is the third biggest state by sales and the biggest loser. Pennsylvania, Illinois and Ohio are also large.
- The loss-making states average a 33.6% discount; every other state averages 4.2%. That is a huge gap, and it points at pricing or discount policy in those states rather than at demand. It's still an association: I did not test product mix state by state.
- Within Central, Consumer customers have only a 3.4% margin (versus 11.8% for Corporate and 13.6% for Home Office).

## 5. Customers: concentrated, and fairly loyal
- Segments by sales: Consumer $1.16M (50.6%), Corporate $706K (30.7%), Home Office $430K (18.7%). Spend per customer is almost the same in each segment (about $2,800 to $3,000), so Consumer leads because it has more customers, not because they spend more.
- The top 20% of customers produce 48.0% of sales; the bottom 20% produce 3.6%.
- Only 12 of 793 customers ordered once. Most place 4 to 8 orders. On average there are 188 days between a customer's orders.
- RFM segments (Python notebook, analysis date 1 Jan 2015):

| Segment | Customers | Share of sales |
|---|---|---|
| Regular | 238 | 25.8% |
| Champions | 105 | 24.2% |
| Loyal / High value | 99 | 22.4% |
| At risk (valuable, gone quiet) | 66 | 10.4% |
| Lapsed | 196 | 10.2% |
| Recent, low frequency | 89 | 7.0% |

- Champions and Loyal / High value together are 204 customers (26% of the base) and 46.6% of sales.
- 100 customers did not order in the last 365 days of the data. 21 of them are high spenders (top two monetary groups) with $122K of past sales: the most obvious win-back list.
- What RFM does and doesn't say: it groups customers by how they behaved. The data has no churn or retention label, so "At risk" and "Lapsed" are descriptions of silence, not proof a customer is gone.

## 6. Shipping: ship mode decides the time, not the region
- Standard Class is 59.8% of orders, Second Class 19.2%, First Class 15.7%, Same Day 5.3%.
- Average days from order to ship: Same Day 0.05, First Class 2.19, Second Class 3.24, Standard 5.00. The ranges don't overlap much (Standard 4 to 7 days, Second Class 2 to 5).
- Average shipping time by region is nearly identical (3.93 to 4.01 days), so I found no regional logistics difference.
- This is the time to ship, not delivery delay: the data has no promised or delivered date, so I can't say anything about lateness.

## Recommended actions (what I'd tell a manager)
1. Put a ceiling on discounts, starting with anything above 20%. Review Tables, Bookcases, Machines and Binders first.
2. Look at pricing and discounting in Texas, Ohio, Pennsylvania and Illinois before looking at demand.
3. Rework Furniture pricing or product mix; it's a third of sales for a sliver of profit.
4. Plan stock and campaigns around September to December; use Q1 for promotions that don't depend on deep discounts.
5. Run a win-back campaign on the 21 high-value customers who have gone quiet.

## Limits on all of this
See the Limitations section in the README. In short: sample data, four years, no cost data, no returns, no promised delivery date, and discount findings are associations.
