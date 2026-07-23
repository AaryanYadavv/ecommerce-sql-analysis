# E-Commerce Sales Analysis (SQL)

SQL project on a sample e-commerce dataset - covers joins, aggregations, subqueries, CTEs, and window functions.

## Files

- `01_schema_and_data.sql` - creates tables and loads sample data
- `02_queries.sql` - 16 queries, basic to intermediate
- `03_cte_queries.sql` - same style queries rewritten using CTEs (WITH clause)

## Schema

```
customers (customer_id, customer_name, city, signup_date)
products  (product_id, product_name, category, price)
orders    (order_id, customer_id, order_date, status)
order_items (order_item_id, order_id, product_id, quantity)
```

## How to run

Written for MySQL (8.0+, needed for CTEs and window functions).

1. Run `01_schema_and_data.sql` first
2. Then run queries from `02_queries.sql` or `03_cte_queries.sql`

For SQLite, replace `DATE_FORMAT(order_date, '%Y-%m')` with `strftime('%Y-%m', order_date)`.
For Postgres, use `TO_CHAR(order_date, 'YYYY-MM')`.

## Next steps

- add a returns table and look at return rate
- connect this to Power BI or Excel for a dashboard
