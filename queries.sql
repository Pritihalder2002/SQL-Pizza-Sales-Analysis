/* =====================================================
   SQL PIZZA SALES ANALYSIS PROJECT
   Author: Priti Halder
   Database: Pizza Sales
   ===================================================== */


/* =====================================================
   BASIC QUERIES
   ===================================================== */

-- 1. Retrieve the total number of orders placed
SELECT 
    COUNT(order_id) AS total_orders
FROM orders;


-- 2. Calculate the total revenue generated from pizza sales
SELECT 
    ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id;


-- 3. Identify the highest-priced pizza
SELECT TOP 1
    pt.name,
    p.price
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
ORDER BY p.price DESC;


-- 4. Identify the most common pizza size ordered
SELECT TOP 1
    p.size,
    COUNT(od.order_details_id) AS total_orders
FROM order_details od
JOIN pizzas p
    ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY total_orders DESC;


-- 5. List the top 5 most ordered pizza types along with their quantities
SELECT TOP 5
    pt.name,
    SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY total_quantity DESC;



/* =====================================================
   INTERMEDIATE QUERIES
   ===================================================== */

-- 6. Total quantity of each pizza category ordered
SELECT
    pt.category,
    SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.category
ORDER BY total_quantity DESC;


-- 7. Distribution of orders by hour of the day
SELECT
    DATEPART(HOUR, order_time) AS order_hour,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY DATEPART(HOUR, order_time)
ORDER BY total_orders DESC;


-- 8. Category-wise distribution of pizzas (count of pizza types)
SELECT
    category,
    COUNT(name) AS total_items
FROM pizza_types
GROUP BY category;


-- 9. Average number of pizzas ordered per day
SELECT
    AVG(total_quantity) AS avg_pizzas_per_day
FROM (
    SELECT
        o.order_date,
        SUM(od.quantity) AS total_quantity
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY o.order_date
) AS daily_orders;


-- 10. Top 3 most ordered pizza types based on revenue
SELECT TOP 3
    pt.name,
    SUM(od.quantity * p.price) AS revenue
FROM pizza_types pt
JOIN pizzas p
    ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY revenue DESC;



/* =====================================================
   ADVANCED QUERIES
   ===================================================== */

-- 11. Percentage contribution of each pizza category to total revenue (CTE)
WITH revenue_cte AS (
    SELECT
        pt.category,
        SUM(od.quantity * p.price) AS category_revenue
    FROM pizza_types pt
    JOIN pizzas p
        ON pt.pizza_type_id = p.pizza_type_id
    JOIN order_details od
        ON od.pizza_id = p.pizza_id
    GROUP BY pt.category
),
total_revenue_cte AS (
    SELECT
        SUM(category_revenue) AS total_revenue
    FROM revenue_cte
)
SELECT
    r.category,
    ROUND(r.category_revenue * 100.0 / t.total_revenue, 2) AS revenue_percentage
FROM revenue_cte r
CROSS JOIN total_revenue_cte t
ORDER BY revenue_percentage DESC;


-- 12. Analyze the cumulative revenue generated over time
SELECT
    order_date,
    SUM(revenue) OVER (ORDER BY order_date) AS cumulative_revenue
FROM (
    SELECT
        o.order_date,
        ROUND(SUM(od.quantity * p.price), 2) AS revenue
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    JOIN pizzas p
        ON od.pizza_id = p.pizza_id
    GROUP BY o.order_date
) AS daily_revenue;


-- 13. Top 3 most ordered pizza types based on revenue for each category
SELECT
    category,
    name,
    revenue
FROM (
    SELECT
        pt.category,
        pt.name,
        SUM(od.quantity * p.price) AS revenue,
        RANK() OVER (
            PARTITION BY pt.category
            ORDER BY SUM(od.quantity * p.price) DESC
        ) AS rn
    FROM pizza_types pt
    JOIN pizzas p
        ON pt.pizza_type_id = p.pizza_type_id
    JOIN order_details od
        ON od.pizza_id = p.pizza_id
    GROUP BY pt.category, pt.name
) ranked_pizzas
WHERE rn <= 3
ORDER BY category, revenue DESC;
