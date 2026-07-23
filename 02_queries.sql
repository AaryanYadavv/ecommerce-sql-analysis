-- queries for the e-commerce project
-- going from basic to a bit more advanced

-- 1. all delivered orders
SELECT order_id, customer_id, order_date
FROM orders
WHERE status = 'Delivered';

-- 2. customers from mumbai, oldest signup first
SELECT customer_name, city, signup_date
FROM customers
WHERE city = 'Mumbai'
ORDER BY signup_date;

-- 3. products above 10000 rs, expensive ones basically
SELECT product_name, category, price
FROM products
WHERE price > 10000
ORDER BY price DESC;

-- 4. how many orders in each status - checking cancellation rate
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status;

-- 5. total units sold per product
SELECT p.product_name, SUM(oi.quantity) AS total_units_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_units_sold DESC;

-- 6. revenue per order (only delivered ones count)
SELECT o.order_id, o.order_date,
       SUM(oi.quantity * p.price) AS order_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY o.order_id, o.order_date
ORDER BY order_revenue DESC;

-- 7. revenue split by category - electronics vs accessories
SELECT p.category, SUM(oi.quantity * p.price) AS category_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY category_revenue DESC;

-- 8. top spending customers
SELECT c.customer_name,
       SUM(oi.quantity * p.price) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_name
ORDER BY total_spent DESC;

-- 9. customers who never ordered anything (left join, filter where no match)
SELECT c.customer_name, c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- 10. monthly revenue trend
-- note: strftime is sqlite. mysql -> DATE_FORMAT(order_date,'%Y-%m'), postgres -> TO_CHAR(order_date,'YYYY-MM')
SELECT strftime('%Y-%m', o.order_date) AS order_month,
       SUM(oi.quantity * p.price) AS monthly_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY order_month
ORDER BY order_month;

-- 11. customers who spent more than the average spend
-- doing this with a subquery inside a subquery, a bit messy but works
SELECT customer_name, total_spent
FROM (
    SELECT c.customer_name,
           SUM(oi.quantity * p.price) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_name
) AS customer_totals
WHERE total_spent > (
    SELECT AVG(sub_total)
    FROM (
        SELECT SUM(oi.quantity * p.price) AS sub_total
        FROM orders o
        JOIN order_items oi ON o.order_id = oi.order_id
        JOIN products p ON oi.product_id = p.product_id
        WHERE o.status = 'Delivered'
        GROUP BY o.customer_id
    ) AS avg_calc
);

-- 12. segmenting customers into gold/silver/bronze based on spend
-- thresholds are just something i picked, would probably ask business team in real life
SELECT customer_name,
       total_spent,
       CASE
           WHEN total_spent >= 60000 THEN 'Gold'
           WHEN total_spent >= 25000 THEN 'Silver'
           ELSE 'Bronze'
       END AS customer_segment
FROM (
    SELECT c.customer_name,
           SUM(oi.quantity * p.price) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_name
) AS spend_summary
ORDER BY total_spent DESC;

-- 13. rank customers by spend using window function
-- used RANK so ties get the same rank instead of being forced 1,2,3
SELECT customer_name,
       total_spent,
       RANK() OVER (ORDER BY total_spent DESC) AS spend_rank
FROM (
    SELECT c.customer_name,
           SUM(oi.quantity * p.price) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_name
) AS spend_summary;

-- 14. running total of monthly revenue
SELECT order_month,
       monthly_revenue,
       SUM(monthly_revenue) OVER (ORDER BY order_month) AS running_total_revenue
FROM (
    SELECT strftime('%Y-%m', o.order_date) AS order_month,
           SUM(oi.quantity * p.price) AS monthly_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'Delivered'
    GROUP BY order_month
) AS monthly;

-- 15. first and latest order date per customer, only repeat customers (more than 1 order)
SELECT c.customer_name,
       MIN(o.order_date) AS first_order,
       MAX(o.order_date) AS latest_order,
       COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_name
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC;

-- 16. best selling product in each category
-- partition by category so ranking resets for each category instead of one global rank
SELECT category, product_name, total_units_sold
FROM (
    SELECT p.category, p.product_name,
           SUM(oi.quantity) AS total_units_sold,
           RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity) DESC) AS rnk
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.category, p.product_name
) ranked
WHERE rnk = 1;
