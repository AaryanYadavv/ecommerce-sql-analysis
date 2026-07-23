# E-Commerce Sales Analysis (SQL)

A small SQL project I built to practice writing real, business-oriented queries
instead of just isolated syntax examples. Covers joins, aggregations, subqueries,
CTEs, and window functions on a made-up but realistic e-commerce dataset.

## Files

- `01_schema_and_data.sql` - creates the 4 tables and loads sample data
- `02_queries.sql` - 16 queries, basic to intermediate
- `03_cte_queries.sql` - same style of queries but written using CTEs (WITH clause)

## Schema

```
customers (customer_id, customer_name, city, signup_date)
products  (product_id, product_name, category, price)
orders    (order_id, customer_id, order_date, status)
order_items (order_item_id, order_id, product_id, quantity)
```

`order_items` exists as its own table because one order can contain more than one
product. If everything was in the `orders` table directly, that would mean either
duplicating order rows or assuming one product per order, which isn't realistic.
This way orders and products connect through a bridge table, and revenue is
calculated on the fly (`quantity * price`) instead of being stored, since storing
it would go stale if prices change.

## What's in the queries

Basic - filtering, sorting, group by, simple joins
Joins + aggregation - multi table joins, left join for customers with no orders, monthly revenue
Subqueries - customers who spent above the average
CASE WHEN - segmenting customers into Gold/Silver/Bronze
Window functions - RANK() for a leaderboard, running totals, best seller per category (partition by)
CTEs - same subquery-based logic rewritten as WITH clauses, plus a multi-step CTE chain and month-over-month growth using LAG()

## A few things I'd explain if asked

**Why a subquery version and a CTE version of similar queries?**
Wanted to actually compare them instead of just reading about the difference.
CTEs end up more readable, especially once you reuse the same result twice (like
in the "above average spend" query) or need multiple steps (like the
segment-then-rank query) - nesting subqueries for that gets messy fast.

**WHERE vs HAVING**
WHERE filters rows before grouping, HAVING filters after aggregation. Used HAVING
in the "repeat customers" query since I needed to filter on COUNT(order_id), which
only exists after grouping.

**RANK() vs ROW_NUMBER()**
Used RANK() for the leaderboard queries since ties should get the same rank -
ROW_NUMBER() would force unique numbers even when two customers spent exactly the same.

**How this would scale**
For a bigger dataset I'd add indexes on the foreign key columns and on order_date
since most queries filter or group by date, and eventually think about partitioning
orders by month.

## Running it

Tested on SQLite. For MySQL swap `strftime('%Y-%m', order_date)` for
`DATE_FORMAT(order_date, '%Y-%m')`, for Postgres use `TO_CHAR(order_date, 'YYYY-MM')`.
Any SQLite/MySQL/Postgres client works - DB Browser for SQLite is the easiest way
to just open it and run queries.

## Possible next steps

- add a returns table and look at return rate by product/category
- add a discount column and see how it affects margin
- connect this to Power BI or Excel for an actual dashboard on top
