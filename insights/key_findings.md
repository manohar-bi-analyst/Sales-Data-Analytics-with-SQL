# Key Findings

Figures come from the three CSVs in `/datasets`, covering orders from
2010-12-29 to 2014-01-28 (1,126 days). Currency is shown as in the source data.

## 1. Headline numbers

| Measure | Value |
|---|---|
| Total sales | 29,356,250 |
| Units sold | 60,423 |
| Sales rows / distinct orders | 60,398 / 27,659 |
| Average order value | 1,061.36 |
| Average unit price | 486.04 |
| Customers (all have purchased) | 18,484 |
| Products in catalogue / ever sold | 295 / 130 |

## 2. Revenue depends almost entirely on bikes

| Category | Revenue | Share of sales |
|---|---|---|
| Bikes | 28,316,272 | 96.46% |
| Accessories | 700,262 | 2.39% |
| Clothing | 339,716 | 1.16% |
| Components | 0 | 0% |

- Components are 127 of the 295 products but have no recorded sales.
- 165 products (56% of the catalogue) were never sold.
- Average cost shows the same split: bikes 949.44, components 264.72,
  clothing 24.80, accessories 13.17.

**Takeaway:** the business is a bike business. Accessories and clothing add
volume but almost no revenue, and the unsold catalogue is a candidate for
review.

## 3. Product concentration

- The top 5 products are all Mountain-200 variants (1.29M to 1.37M each)
  and together make up 22.7% of revenue. The best is Mountain-200 Black-46
  at 1,373,454.
- The 5 lowest sellers are Racing Socks-L (2,430), Racing Socks-M (2,682),
  Patch Kit (6,382), Bike Wash (7,272) and Touring Tire Tube (7,440).
- By cost band, 110 products cost under 100, 101 cost 100 to 500, 45 cost
  500 to 1,000 and 39 cost over 1,000.
- In the product report view, 115 of 130 sold products are "High-performers"
  (sales of 20,000 or more), 13 are Mid-Range and 2 are Low. The thresholds
  are too low to separate products; percentile-based cut-offs would work better.
- 28 of 130 sold products had no sale in the last 6 months of the data.

## 4. Geography

| Country | Customers | Revenue | Share of revenue |
|---|---|---|---|
| United States | 7,482 | 9,162,327 | 31.2% |
| Australia | 3,591 | 9,060,172 | 30.9% |
| United Kingdom | 1,913 | 3,391,376 | 11.6% |
| Germany | 1,780 | 2,894,066 | 9.9% |
| France | 1,810 | 2,643,751 | 9.0% |
| Canada | 1,571 | 1,977,738 | 6.7% |
| Unknown | 337 | 226,820 | 0.8% |

The US and Australia generate about 62% of revenue. Australia has fewer than
half the US customer count but almost the same revenue, so revenue per
customer is much higher there. By units the US leads clearly (20,481 vs
13,346).

## 5. Trend over time

| Year | Sales | Customers | Note |
|---|---|---|---|
| 2010 | 43,419 | 14 | partial year (3 days) |
| 2011 | 7,075,088 | 2,216 | |
| 2012 | 5,842,231 | 3,255 | -17.4% vs 2011 |
| 2013 | 16,344,878 | 17,427 | +179.8% vs 2012 |
| 2014 | 45,642 | 834 | partial year (January) |

- 2013 was the breakout year. December 2013 was the best month at 1,874,128.
- 12,521 of the 18,484 customers (68%) placed their first order in 2013.
- The average sale per line fell from about 3,193 in 2011 to about 310 in
  2013 while unit volume rose from 2,216 to 52,807. This is consistent with
  a shift toward many low-priced items, and is worth confirming with a
  category-by-year breakdown.
- Of the 65 products sold in both 2012 and 2013, 62 grew year over year.
- 2010 and 2014 are partial years, so growth rates involving them are not
  meaningful. The YoY query in `02_advanced_analytics_report.sql` uses
  2011 to 2013 only.

## 6. Customers

| Segment | Customers | % of customers | Revenue | % of revenue |
|---|---|---|---|---|
| VIP (12+ months, spend > 5,000) | 1,619 | 8.8% | 10,562,001 | 36.0% |
| Regular (12+ months, spend <= 5,000) | 2,037 | 11.0% | 6,999,831 | 23.8% |
| New (under 12 months) | 14,828 | 80.2% | 11,794,418 | 40.2% |

- VIPs are under 9% of customers but bring 36% of revenue.
- 11,842 customers have a lifespan of zero months, meaning all their orders
  fell in a single month. Only 37.1% of customers ordered more than once.
- The 10 biggest customers spent 12,914 to 13,294 each, about 0.45% of
  revenue combined, so there is no dependence on a single buyer.
- Customer ages as of the last order date: oldest 97 (born 1916-02-10),
  youngest 27 (born 1986-06-25). Gender split is 9,341 male and
  9,128 female, with 15 unknown.

**Takeaway:** growth came from acquiring many new customers in 2013, and
most have not yet repeated. Converting them into repeat buyers is the main
revenue opportunity.

## 7. Data quality notes

- 19 sales rows have no order date (4,992 in sales). They count in total
  sales but are excluded from time-based queries, so the yearly running
  total ends at 29,351,258.
- 337 customers have no country, 15 no gender and 17 no birthdate.
- 7 products (all pedals) have no category; none of them were sold.
- Sales equal price times quantity on every row, and there are no duplicate
  rows or orphan keys between the fact and dimension tables.

## 8. Recommendations

1. Protect the Mountain-200 range, which is the largest single source of revenue.
2. Review the 165 unsold products, including the whole Components category.
3. Run a repeat-purchase campaign aimed at the 2013 cohort.
4. Look at why average sale value fell in 2013 before judging growth on
   volume alone.
