# How to get the data

The raw dataset is **not committed** to this repo (see `.gitignore`). Download it
yourself and drop the CSVs into `data/raw/`.

## Dataset: Brazilian E-Commerce Public Dataset by Olist

- **Source:** Kaggle — search "Brazilian E-Commerce Public Dataset by Olist"
  (https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **License:** CC BY-NC-SA 4.0 — free for a non-commercial portfolio. Keep the
  attribution in the project README.
- **Size:** ~100k orders across 9 related CSV files.

## Steps

1. Download the dataset ZIP from Kaggle (free account required).
2. Extract it.
3. Copy these files into `data/raw/`:

   ```
   olist_orders_dataset.csv
   olist_order_items_dataset.csv
   olist_customers_dataset.csv
   olist_products_dataset.csv
   olist_sellers_dataset.csv
   olist_order_payments_dataset.csv
   olist_order_reviews_dataset.csv
   olist_geolocation_dataset.csv
   product_category_name_translation.csv
   ```

After that, follow the "How to reproduce" section in the root `README.md`.
