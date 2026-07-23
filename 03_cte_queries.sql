-- same queries as before but using CTEs (WITH clause) instead of subqueries
-- CTEs are cleaner when you reuse the same subquery more than once,
-- or when you need to build a query in multiple steps

-- above average spenders, but with a CTE this time
-- customer_spend gets used twice below (once for the list, once for the avg)
-- so no need to write the same group by logic twice like in the subquery version
WITH customer_spend AS (
    SELECT c.customer_name, SUM(oi.quantity * p.price) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_name
)
SELECT customer_name, total_spent
FROM customer_spend
WHERE total_spent > (SELECT AVG(total_spent) FROM customer_spend)
ORDER BY total_spent DESC;


-- running total of monthly revenue, cte version
WITH monthly_revenue AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
           SUM(oi.quantity * p.price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY order_month
)
SELECT order_month, revenue,
       SUM(revenue) OVER (ORDER BY order_month) AS running_total
FROM monthly_revenue;


-- ranking customers within their own segment (gold/silver/bronze)
-- this needs two steps so chaining two CTEs together instead of nesting subqueries,
-- much easier to read this way
WITH customer_spend AS (
    -- step 1, get total spend per customer
    SELECT c.customer_id, c.customer_name,
           SUM(oi.quantity * p.price) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name
),
segmented AS (
    -- step 2, assign segment based on step 1 result
    SELECT customer_name, total_spent,
           CASE
               WHEN total_spent >= 60000 THEN 'Gold'
               WHEN total_spent >= 25000 THEN 'Silver'
               ELSE 'Bronze'
           END AS segment
    FROM customer_spend
)
-- step 3, rank inside each segment
SELECT segment, customer_name, total_spent,
       RANK() OVER (PARTITION BY segment ORDER BY total_spent DESC) AS rank_in_segment
FROM segmented
ORDER BY segment, rank_in_segment;


-- month over month growth %, using LAG to get previous month's revenue
WITH monthly_revenue AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
           SUM(oi.quantity * p.price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY order_month
),
with_prev AS (
    SELECT order_month, revenue,
           LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue
    FROM monthly_revenue
)
SELECT order_month, revenue, prev_month_revenue,
       ROUND(100.0 * (revenue - prev_month_revenue) / prev_month_revenue, 1) AS mom_growth_pct
FROM with_prev;
