
USE BikeStores;
GO

-- Q1

SELECT TOP 10
    first_name AS First_Name,
    last_name AS Last_Name,
    email AS Email,
    city AS City,
    state AS STATE
FROM sales.customers
WHERE state = 'NY'
AND phone IS NULL
ORDER BY last_name, first_name;


-- Q2

SELECT
    product_id,
    product_name,
    model_year,
    list_price
FROM production.products
WHERE model_year IN (2017, 2018)
AND list_price BETWEEN 500 AND 1500
AND product_name LIKE '%Trek%'
AND product_name NOT LIKE '%Kids%'
ORDER BY list_price DESC;


-- Q3 A

SELECT DISTINCT
    order_status
FROM sales.orders;


-- Q3 B

SELECT
    order_id,
    customer_id,
    store_id,
    order_date,
    required_date
FROM sales.orders
WHERE shipped_date IS NULL
AND store_id IN (1, 3)
AND order_date >= '20180101'
AND order_date < '20190101'
ORDER BY order_date;


-- Q4

SELECT
    o.order_id,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    p.product_name,
    b.brand_name,
    cat.category_name,
    oi.quantity,
    oi.list_price,
    oi.discount,
    oi.quantity * oi.list_price * (1 - oi.discount) AS line_revenue
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi
    ON o.order_id = oi.order_id
INNER JOIN sales.customers AS c
    ON o.customer_id = c.customer_id
INNER JOIN production.products AS p
    ON oi.product_id = p.product_id
INNER JOIN production.brands AS b
    ON p.brand_id = b.brand_id
INNER JOIN production.categories AS cat
    ON p.category_id = cat.category_id
WHERE o.order_id = 1;


-- Q5

SELECT
    s.staff_id,
    s.first_name,
    s.last_name,
    st.store_name,
    COALESCE(
        CONCAT(m.first_name, ' ', m.last_name),
        'No Manager'
    ) AS manager_name
FROM sales.staffs AS s
LEFT JOIN sales.stores AS st
    ON s.store_id = st.store_id
LEFT JOIN sales.staffs AS m
    ON s.manager_id = m.staff_id;


-- Q6

SELECT
    p.product_id,
    p.product_name,
    b.brand_name,
    p.model_year
FROM production.products AS p
INNER JOIN production.brands AS b
    ON p.brand_id = b.brand_id
LEFT JOIN sales.order_items AS oi
    ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;


-- Q7 A

CREATE OR ALTER VIEW sales.vw_order_line_details
AS
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    st.store_name,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    p.product_name,
    b.brand_name,
    cat.category_name,
    oi.quantity,
    oi.list_price,
    oi.discount,
    oi.quantity * oi.list_price * (1 - oi.discount) AS line_revenue
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi
    ON o.order_id = oi.order_id
INNER JOIN sales.customers AS c
    ON o.customer_id = c.customer_id
INNER JOIN sales.stores AS st
    ON o.store_id = st.store_id
INNER JOIN production.products AS p
    ON oi.product_id = p.product_id
INNER JOIN production.brands AS b
    ON p.brand_id = b.brand_id
INNER JOIN production.categories AS cat
    ON p.category_id = cat.category_id;
GO


-- Q7 B

SELECT *
FROM sales.vw_order_line_details
WHERE order_date >= '20180101'
AND order_date < '20180201'
ORDER BY order_date, order_id;


-- Q8 A

CREATE OR ALTER VIEW production.vw_product_catalog
AS
SELECT
    p.product_id,
    p.product_name,
    b.brand_name,
    cat.category_name,
    p.model_year,
    p.list_price
FROM production.products AS p
INNER JOIN production.brands AS b
    ON p.brand_id = b.brand_id
INNER JOIN production.categories AS cat
    ON p.category_id = cat.category_id;
GO


-- Q8 B

SELECT *
FROM production.vw_product_catalog
WHERE category_name = 'Electric Bikes'
AND list_price > 3000
ORDER BY list_price DESC;


-- Q9

SELECT
    store_name,
    YEAR(order_date) AS order_year,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(line_revenue) AS total_revenue
FROM sales.vw_order_line_details
GROUP BY
    store_name,
    YEAR(order_date)
ORDER BY
    store_name,
    order_year;


-- Q10

SELECT
    b.brand_name,
    COUNT(p.product_id) AS product_count,
    MIN(p.list_price) AS minimum_price,
    AVG(p.list_price) AS average_price,
    MAX(p.list_price) AS maximum_price
FROM production.brands AS b
INNER JOIN production.products AS p
    ON b.brand_id = p.brand_id
GROUP BY b.brand_name
HAVING COUNT(p.product_id) > 10
ORDER BY average_price DESC;


-- Q11

SELECT
    p.product_name,
    cat.category_name,
    p.list_price,
    (
        SELECT AVG(p2.list_price)
        FROM production.products AS p2
        WHERE p2.category_id = p.category_id
    ) AS category_average_price
FROM production.products AS p
INNER JOIN production.categories AS cat
    ON p.category_id = cat.category_id
WHERE p.list_price > (
    SELECT AVG(p2.list_price)
    FROM production.products AS p2
    WHERE p2.category_id = p.category_id
);


-- Q12 A

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.email,
    c.state
FROM sales.customers AS c
WHERE c.customer_id IN (
    SELECT customer_id
    FROM sales.orders
    WHERE order_date >= '20160101'
    AND order_date < '20170101'
)
AND c.customer_id NOT IN (
    SELECT customer_id
    FROM sales.orders
    WHERE order_date >= '20180101'
    AND order_date < '20190101'
);


-- Q12 B

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.email,
    c.state
FROM sales.customers AS c
WHERE EXISTS (
    SELECT 1
    FROM sales.orders AS o
    WHERE o.customer_id = c.customer_id
    AND o.order_date >= '20160101'
    AND o.order_date < '20170101'
)
AND NOT EXISTS (
    SELECT 1
    FROM sales.orders AS o
    WHERE o.customer_id = c.customer_id
    AND o.order_date >= '20180101'
    AND o.order_date < '20190101'
);


-- Q13

WITH StoreRevenue AS (
    SELECT
        store_name,
        SUM(line_revenue) AS total_revenue
    FROM sales.vw_order_line_details
    GROUP BY store_name
),
AverageRevenue AS (
    SELECT
        AVG(total_revenue) AS average_revenue
    FROM StoreRevenue
)
SELECT
    sr.store_name,
    sr.total_revenue,
    ar.average_revenue,
    sr.total_revenue - ar.average_revenue AS difference
FROM StoreRevenue AS sr
CROSS JOIN AverageRevenue AS ar
WHERE sr.total_revenue > ar.average_revenue;


-- Q14

WITH StaffHierarchy AS (
    SELECT
        staff_id,
        first_name,
        last_name,
        manager_id,
        1 AS hierarchy_level,
        CAST(
            CONCAT(first_name, ' ', last_name)
            AS VARCHAR(MAX)
        ) AS reporting_path
    FROM sales.staffs
    WHERE manager_id IS NULL

    UNION ALL

    SELECT
        s.staff_id,
        s.first_name,
        s.last_name,
        s.manager_id,
        sh.hierarchy_level + 1,
        CAST(
            CONCAT(
                sh.reporting_path,
                ' > ',
                s.first_name,
                ' ',
                s.last_name
            ) AS VARCHAR(MAX)
        )
    FROM sales.staffs AS s
    INNER JOIN StaffHierarchy AS sh
        ON s.manager_id = sh.staff_id
)
SELECT
    staff_id,
    CONCAT(first_name, ' ', last_name) AS staff_full_name,
    manager_id,
    hierarchy_level AS [level],
    reporting_path
FROM StaffHierarchy
ORDER BY hierarchy_level, staff_id
OPTION (MAXRECURSION 0);


-- Q15 A

WITH ProductRevenue AS (
    SELECT
        cat.category_name,
        p.product_name,
        SUM(oi.quantity) AS total_quantity,
        SUM(
            oi.quantity * oi.list_price * (1 - oi.discount)
        ) AS total_revenue
    FROM sales.orders AS o
    INNER JOIN sales.order_items AS oi
        ON o.order_id = oi.order_id
    INNER JOIN production.products AS p
        ON oi.product_id = p.product_id
    INNER JOIN production.categories AS cat
        ON p.category_id = cat.category_id
    WHERE o.order_date >= '20170101'
    AND o.order_date < '20180101'
    GROUP BY
        cat.category_name,
        p.product_name
),
RankedProducts AS (
    SELECT
        category_name,
        product_name,
        total_quantity,
        total_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY category_name
            ORDER BY total_revenue DESC
        ) AS product_rank
    FROM ProductRevenue
)
SELECT
    category_name,
    product_name,
    total_quantity,
    total_revenue,
    product_rank
FROM RankedProducts
WHERE product_rank <= 3
ORDER BY category_name, product_rank;


-- Q15 B

WITH Months AS (
    SELECT 1 AS month_number

    UNION ALL

    SELECT month_number + 1
    FROM Months
    WHERE month_number < 12
),
MonthlySales AS (
    SELECT
        MONTH(o.order_date) AS month_number,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(
            oi.quantity * oi.list_price * (1 - oi.discount)
        ) AS total_revenue
    FROM sales.orders AS o
    INNER JOIN sales.order_items AS oi
        ON o.order_id = oi.order_id
    WHERE o.order_date >= '20170101'
    AND o.order_date < '20180101'
    GROUP BY MONTH(o.order_date)
)
SELECT
    m.month_number,
    DATENAME(
        MONTH,
        DATEFROMPARTS(2017, m.month_number, 1)
    ) AS month_name,
    COALESCE(ms.total_orders, 0) AS total_orders,
    COALESCE(ms.total_revenue, 0) AS total_revenue
FROM Months AS m
LEFT JOIN MonthlySales AS ms
    ON m.month_number = ms.month_number
ORDER BY m.month_number
OPTION (MAXRECURSION 12);
