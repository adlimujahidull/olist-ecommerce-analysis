# Key Findings

> **⚠️ Make this yours before using it.** Every number below was computed by
> running `sql/04_analysis.sql` on the real Olist data (Sep 2016 – Oct 2018,
> ~99k orders, **R$15.4M** in delivered revenue). The numbers are real, but the
> **"so what" lines are drafts** — rewrite them in your own words and make sure
> you can defend each one in an interview. Delete this banner when you're done.
>
> Data window note: orders span Sep 2016–Oct 2018, but volume is only dense
> from **Jan 2017 to Aug 2018**, so the trend charts focus on that window.

## 1. Revenue grew ~8× through 2017, then plateaued in 2018
- **Finding:** Monthly delivered revenue rose from **R$127k (Jan 2017)** to roughly
  **R$1.0–1.15M/month** through 2018, with a clear peak of **R$1.15M in Nov 2017**
  (Black Friday). Cumulative delivered revenue reached **R$15.4M**.
- **Chart:** `figures/01_revenue_trend.png`
- **So what (draft):** The business scaled fast for ~18 months, then growth
  flattened — worth investigating whether that's market saturation or a data
  cut-off effect.

## 2. Revenue is spread across many categories, led by health & beauty
- **Finding:** Top categories by delivered revenue: **health_beauty R$1.41M**,
  **watches_gifts R$1.26M**, **bed_bath_table R$1.23M**, sports_leisure R$1.12M,
  computers_accessories R$1.03M. No single category dominates.
- **Chart:** `figures/02_top_categories.png`
- **So what (draft):** Revenue is diversified, so no one category is a single
  point of failure — but the long tail also means marketing can't focus on just
  one or two lines.

## 3. Revenue is heavily concentrated in the Southeast
- **Finding:** **São Paulo (SP) alone = 37.4%** of delivered revenue; the top 3
  states (SP, RJ, MG) together account for **62.5%**.
- **Chart:** `figures/03_revenue_by_state.png`
- **So what (draft):** Demand is geographically lopsided — an opportunity to grow
  under-served states, but also a logistics/marketing concentration risk.

## 4. Slow delivery is strongly associated with bad reviews
- **Finding:** Average delivery time is **12.5 days** overall. 5-star orders
  averaged **10.6 days**; 1-star orders averaged **21.3 days** — roughly **2×**
  longer.
- **Chart:** `figures/04_delivery_vs_review.png`
- **So what (draft):** Delivery speed is one of the clearest levers on customer
  satisfaction; cutting the worst delivery times should directly lift ratings.

## 5. Credit card dominates; voucher orders are smallest
- **Finding:** **credit_card = 75.2%** of orders (AOV **R$163.94**),
  **boleto = 19.5%** (AOV R$145.03), debit_card 1.5%, voucher 3.8% (lowest AOV at
  R$98.15).
- **Chart:** `figures/05_payment_types.png`
- **So what (draft):** Credit installments likely enable larger baskets;
  supporting/marketing them (and boleto) matters more than vouchers.

## 6. Almost no one buys twice
- **Finding:** **96.9%** of customers are one-time buyers; only **3.1%** ordered
  more than once.
- **Chart:** `figures/06_repeat_vs_onetime.png`
- **So what (draft):** Retention is the biggest untapped opportunity — even a
  small lift in repeat rate would move revenue a lot given the one-time skew.

## 7. Books rate best; office furniture rates worst
- **Finding:** Highest average review scores (≥100 reviews): **books_general_interest
  4.45**, luggage_accessories 4.32. Lowest: **office_furniture 3.49**,
  fashion_male_clothing 3.64, fixed_telephony 3.68.
- **Chart:** `figures/07_review_by_category.png`
- **So what (draft):** Low-scoring categories (often bulky furniture) likely
  suffer from delivery/quality issues — a target list for supplier review.

## 8. (My question) Which categories carry the heaviest shipping burden?
- **Question:** For which categories is freight the largest share of item price?
- **Finding:** **christmas_supplies 36.5%**, signaling_and_security 30.4%,
  **electronics 29.5%**, food_drink 29.4% — freight can exceed a third of the
  item's price.
- **Chart:** `figures/08_freight_burden.png`
- **So what (draft):** High freight-to-price ratios hurt margin and conversion;
  these categories are candidates for shipping subsidies, bundling, or regional
  fulfillment.
