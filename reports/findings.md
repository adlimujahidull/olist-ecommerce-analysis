# Key Findings

All numbers below come from running the SQL in `sql/` on the real Olist data
(Sep 2016 – Oct 2018, ~99k orders, **R$15.4M** delivered revenue). Charts are in
`reports/figures/`.

> Note to self: read each "So what" and make sure I can explain it out loud in an
> interview — these are my numbers to defend.

## 1. Revenue grew ~8× through 2017, then plateaued in 2018
Monthly delivered revenue rose from **R$127k (Jan 2017)** to roughly
**R$1.0–1.15M/month** in 2018, peaking at **R$1.15M in Nov 2017** (Black Friday).
Cumulative delivered revenue reached **R$15.4M**.
*Chart:* `figures/01_revenue_trend.png`
**So what:** The platform scaled fast for ~18 months and then growth flattened —
worth checking whether that's market saturation or the dataset's cut-off.

## 2. Revenue is spread across many categories, led by health & beauty
Top categories by delivered revenue: **health_beauty R$1.41M**,
**watches_gifts R$1.26M**, **bed_bath_table R$1.23M**, sports_leisure R$1.12M,
computers_accessories R$1.03M.
*Chart:* `figures/02_top_categories.png`
**So what:** Revenue is diversified, so no single category is a point of failure,
but the long tail also means marketing can't lean on just one or two lines.

## 3. Revenue is heavily concentrated in the Southeast
**São Paulo alone is 37.4%** of delivered revenue; the top 3 states (SP, RJ, MG)
together make up **62.5%**.
*Chart:* `figures/03_revenue_by_state.png`
**So what:** Demand is geographically lopsided — an opportunity to grow
under-served states, but also a logistics and marketing concentration risk.

## 4. Slow delivery is strongly associated with bad reviews
Average delivery time is **12.5 days** overall. 5-star orders averaged
**10.6 days**; 1-star orders averaged **21.3 days** — about **2× longer**.
*Chart:* `figures/04_delivery_vs_review.png`
**So what:** Delivery speed is one of the clearest levers on satisfaction; cutting
the worst delivery times should directly lift ratings.

## 5. Credit card dominates; voucher orders are smallest
**credit_card = 75.2%** of orders (AOV **R$163.94**), **boleto = 19.5%**
(AOV R$145.03), debit_card 1.5%, voucher 3.8% (lowest AOV, R$98.15).
*Chart:* `figures/05_payment_types.png`
**So what:** Credit installments likely enable larger baskets, so supporting credit
and boleto matters more than vouchers.

## 6. Almost no one buys twice
**96.9%** of customers are one-time buyers; only **3.1%** ever order again.
*Chart:* `figures/06_repeat_vs_onetime.png`
**So what:** Retention is the single biggest untapped opportunity — see findings
9–10 for the deeper dive.

## 7. Books rate best; office furniture rates worst
Highest average review scores (≥100 reviews): **books_general_interest 4.45**,
luggage_accessories 4.32. Lowest: **office_furniture 3.49**,
fashion_male_clothing 3.64, fixed_telephony 3.68.
*Chart:* `figures/07_review_by_category.png`
**So what:** Low-scoring categories (often bulky furniture) likely suffer from
delivery or quality issues — a target list for supplier review.

## 8. (My question) Which categories carry the heaviest shipping burden?
Freight as a share of item price is highest for **christmas_supplies 36.5%**,
signaling_and_security 30.4%, **electronics 29.5%**, food_drink 29.4% — freight can
exceed a third of the item's price.
*Chart:* `figures/08_freight_burden.png`
**So what:** High freight-to-price ratios hurt margin and conversion; these
categories are candidates for shipping subsidies, bundling, or regional fulfillment.

---

# Deeper dive: customer value & retention

## 9. A few segments carry most of the revenue
Scoring every customer on Recency, Frequency, and Monetary value (RFM), two
segments stand out: **"Recent big spenders" = 28.1%** of revenue (14,782 customers)
and **"At risk — high value, lapsed" = 27.5%** (14,142 customers). True repeat
buyers ("Champions" + "Loyal") are only ~3,000 customers (~6% of revenue).
*Chart:* `figures/09_rfm_segments.png`
**So what:** Over a quarter of revenue sits in an "at risk, lapsed" group — a clear
win-back target — while genuine loyalty is tiny and worth protecting.

## 10. Retention collapses almost immediately
Cohort analysis shows that of every acquisition cohort, only about **0.5%** order
again the next month, and later months stay near zero.
*Chart:* `figures/10_cohort_retention.png`
**So what:** This is effectively a single-purchase marketplace. Even a small,
sustained lift in repeat rate (loyalty incentives, post-purchase follow-up) would
compound into significant revenue given how large the one-time base is.
