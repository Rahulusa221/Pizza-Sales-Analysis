-- ============================================================
--         PIZZA SALES - MYSQL SOLUTIONS
-- ============================================================
-- Tables Used:
--   orders          (order_id, date, time)
--   order_details   (order_details_id, order_id, pizza_id, quantity)
--   pizzas          (pizza_id, pizza_type_id, size, price)
--   pizza_types     (pizza_type_id, name, category, ingredients)
-- ============================================================


-- Q1. Retrieve the total number of orders placed.
-- ============================================================
SELECT 
    COUNT(order_id) AS total_orders
FROM orders;


-- Q2. Calculate the total revenue generated from pizza sales.
-- ============================================================
SELECT 
    ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id;


-- Q3. Identify the highest-priced pizza.
-- ============================================================
SELECT 
    pt.name        AS pizza_name,
    p.size,
    p.price        AS highest_price
FROM pizzas p
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
ORDER BY p.price DESC
LIMIT 1;


-- Q4. Identify the most common pizza size ordered.
-- ============================================================
SELECT 
    p.size,
    SUM(od.quantity) AS total_quantity_ordered
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY total_quantity_ordered DESC
LIMIT 1;


-- Q5. List the top 5 most ordered pizza types along with their quantities.
-- ============================================================
SELECT 
    pt.name           AS pizza_name,
    SUM(od.quantity)  AS total_quantity
FROM order_details od
JOIN pizzas p       ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_quantity DESC
LIMIT 5;



-- Q6. Find the total quantity of each pizza category ordered.
-- ============================================================
SELECT 
    pt.category,
    SUM(od.quantity) AS total_quantity
FROM order_details od
JOIN pizzas p       ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category
ORDER BY total_quantity DESC;


-- Q7. Determine the distribution of orders by hour of the day.
-- ============================================================
SELECT 
    HOUR(time)       AS order_hour,
    COUNT(order_id)  AS total_orders
FROM orders
GROUP BY order_hour
ORDER BY order_hour;


-- Q8. Find the category-wise distribution of pizzas.
-- ============================================================
SELECT 
    category,
    COUNT(pizza_type_id) AS number_of_pizza_types
FROM pizza_types
GROUP BY category
ORDER BY number_of_pizza_types DESC;


-- Q9. Group orders by date and calculate the average number
--     of pizzas ordered per day.
-- ============================================================
SELECT 
    ROUND(AVG(daily_total), 0) AS avg_pizzas_per_day
FROM (
    SELECT 
        o.date,
        SUM(od.quantity) AS daily_total
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY o.date
) AS daily_orders;


-- Q10. Determine the top 3 most ordered pizza types based on revenue.
-- ============================================================
SELECT 
    pt.name                            AS pizza_name,
    ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p       ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name
ORDER BY total_revenue DESC
LIMIT 3;


 

-- Q11. Calculate the percentage contribution of each pizza type
--      to total revenue.
-- ============================================================
SELECT 
    pt.category,
    ROUND(
        SUM(od.quantity * p.price) /
        (SELECT SUM(od2.quantity * p2.price)
         FROM order_details od2
         JOIN pizzas p2 ON od2.pizza_id = p2.pizza_id) * 100
    , 2) AS revenue_percentage
FROM order_details od
JOIN pizzas p       ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category
ORDER BY revenue_percentage DESC;


-- Q12. Analyze the cumulative revenue generated over time.
-- ============================================================
SELECT 
    date,
    daily_revenue,
    ROUND(SUM(daily_revenue) OVER (ORDER BY date), 2) AS cumulative_revenue
FROM (
    SELECT 
        o.date,
        SUM(od.quantity * p.price) AS daily_revenue
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    JOIN pizzas p         ON od.pizza_id = p.pizza_id
    GROUP BY o.date
) AS daily_sales
ORDER BY date;


-- Q13. Determine the top 3 most ordered pizza types based on
--      revenue for each pizza category.
-- ============================================================
SELECT 
    category,
    pizza_name,
    total_revenue,
    revenue_rank
FROM (
    SELECT 
        pt.category,
        pt.name                              AS pizza_name,
        ROUND(SUM(od.quantity * p.price), 2) AS total_revenue,
        RANK() OVER (
            PARTITION BY pt.category
            ORDER BY SUM(od.quantity * p.price) DESC
        ) AS revenue_rank
    FROM order_details od
    JOIN pizzas p       ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
) AS ranked
WHERE revenue_rank <= 3
ORDER BY category, revenue_rank;


-- ============================================================
--                     END OF SOLUTIONS
-- ============================================================
