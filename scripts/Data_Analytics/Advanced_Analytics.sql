
-------------------------------------------------------
         -- CHANGE OVER TIME ANALYSIS
-------------------------------------------------------
-- Change over time
-- Change over years is a high level overview that helps with strategic decision-making
-- Change over months regardless of the year gives detailed insights to discover seasonality in your data

-- How is the business changes over time in years
SELECT
  YEAR(order_date) AS order_year,
  SUM(sales_amount) AS total_sales,
  SUM(quantity) AS total_quantity,
  COUNT(DISTINCT customer_key) AS total_customers
FROM gold.fact_sales
WHERE YEAR(order_date) IS NOT NULL
GROUP BY YEAR(order_date)
ORDER BY SUM(sales_amount) DESC;


-- How is the business changes over time in months regardless of the year
SELECT
  MONTH(order_date) AS order_month,
  SUM(sales_amount) AS total_sales,
  SUM(quantity) AS total_quantity,
  COUNT(DISTINCT customer_key) AS total_customers
FROM gold.fact_sales
WHERE YEAR(order_date) IS NOT NULL
GROUP BY MONTH(order_date)
ORDER BY SUM(sales_amount) DESC;


-- Using DATETRUNC function in years
SELECT
  DATETRUNC(year, order_date) AS order_date,
  SUM(sales_amount) AS total_sales,
  COUNT(DISTINCT customer_key) AS total_customers,
  SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(year, order_date)
ORDER BY DATETRUNC(year, order_date);


-- Using DATETRUNC function in months
SELECT
  DATETRUNC(month, order_date) AS order_date,
  SUM(sales_amount) AS total_sales,
  COUNT(DISTINCT customer_key) AS total_customers,
  SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(month, order_date)
ORDER BY DATETRUNC(month, order_date);


-- If you want to customize the date format 
-- Here we have to pay attention because we mixed numbers and strings and 
-- it's going to be ordered by only year(numeric) not months (string)
SELECT
  FORMAT(order_date, 'yyyy-MMM') AS order_date,
  SUM(sales_amount) AS total_sales,
  COUNT(DISTINCT customer_key) AS total_customers,
  SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY FORMAT(order_date, 'yyyy-MMM')
ORDER BY FORMAT(order_date, 'yyyy-MMM');


-- Retrieve total monthly sales for the year 2013, grouped by month and sorted by highest sales.
SELECT 
    YEAR(order_date) AS order_year,
    DATENAME(MONTH, order_date) AS order_month,
    SUM(sales_amount) AS total_sales
FROM gold.fact_sales
WHERE YEAR(order_date) IS NOT NULL AND YEAR(order_date) = 2013
GROUP BY YEAR(order_date), DATENAME(MONTH, order_date)
ORDER BY SUM(sales_amount) DESC;

-----------------------------------------
         -- CUMULATIVE ANALYSIS
-----------------------------------------

-- Calculate the total sales per month and the running total of sales over time 
SELECT 
    order_date,
    total_sales,
    SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales
FROM 
(
    SELECT
    DATETRUNC(month, order_date) AS order_date,
    SUM(sales_amount) total_sales
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(month, order_date)
)t;


-- Calculate the total sales per month and the running total of sales over time for every year 
SELECT 
    order_date,
    total_sales,
    SUM(total_sales) OVER (PARTITION BY order_date ORDER BY order_date) AS running_total_sales
FROM 
(
    SELECT
    DATETRUNC(month, order_date) AS order_date,
    SUM(sales_amount) total_sales
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(month, order_date)
)t;

-- Calculate the total sales per month and the running total of sales over time for every year 
-- Calculate also the moving average of the price
SELECT 
    order_date,
    total_sales,
    SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales,
    avg_price,
    AVG(avg_price) OVER (ORDER BY order_date) AS moving_average_price
FROM 
(
    SELECT
    DATETRUNC(year, order_date) AS order_date,
    SUM(sales_amount) total_sales,
    AVG(price) AS avg_price
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(year, order_date)
)t;

---------------------------------------------------
          -- PERFORMANCE ANALYSIS
---------------------------------------------------

/* Analyze the yearly performance of products by comparing their sales
   to both the average sales performance of the product and the previous year's sales 
   My comment on this question: it must be done in different steps as follow: */

-- Step 1: Analyze yearly performance of products by comparing their sales
SELECT
  YEAR(f.order_date) AS order_year,
  p.product_name,
  SUM(f.sales_amount) AS current_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY
  YEAR(f.order_date),
  p.product_name;


-- Analyze yearly product performance by calculating each product's annual sales 
-- and comparing it to its overall average sales across all years
-- ANSWER: The CTE computes yearly sales per product while the outer query adds the average sales per product using a window function
WITH yearly_performance_sales AS
(
SELECT
  YEAR(f.order_date) AS order_year,
  p.product_name,
  SUM(f.sales_amount) AS current_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY
  YEAR(f.order_date),
  p.product_name
  ) 
  SELECT
      order_year,
      product_name,
      current_sales,
      AVG(current_sales) OVER(PARTITION BY product_name) AS avg_sales
  FROM yearly_performance_sales
  ORDER BY product_name, order_year;


-- Step 3: Analyze yearly performance of products by comparing their sales to the average sales of the product
WITH yearly_performance_sales AS
(
SELECT
  YEAR(f.order_date) AS order_year,
  p.product_name,
  SUM(f.sales_amount) AS current_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY
  YEAR(f.order_date),
  p.product_name
  ) 
  SELECT
      order_year,
      product_name,
      current_sales,
      AVG(current_sales) OVER(PARTITION BY product_name) AS avg_sales,
      current_sales - AVG(current_sales) OVER(PARTITION BY product_name) AS diff_average,
      CASE WHEN  current_sales - AVG(current_sales) OVER(PARTITION BY product_name) > 0 THEN 'Above Average'
           WHEN  current_sales - AVG(current_sales) OVER(PARTITION BY product_name) < 0 THEN 'Below Average'
           ELSE 'Average'
      END average_change -- Yearly performance of sales to average sales
  FROM yearly_performance_sales
  ORDER BY product_name, order_year;


-- Step 4: Calculate the previous year's sales
WITH yearly_performance_sales AS
(
SELECT
  YEAR(f.order_date) AS order_year,
  p.product_name,
  SUM(f.sales_amount) AS current_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY
  YEAR(f.order_date),
  p.product_name
  ) 
  SELECT
      order_year,
      product_name,
      current_sales,
      AVG(current_sales) OVER(PARTITION BY product_name) AS avg_sales,
      current_sales - AVG(current_sales) OVER(PARTITION BY product_name) AS diff_average,
      CASE WHEN  current_sales - AVG(current_sales) OVER(PARTITION BY product_name) > 0 THEN 'Above Average'
           WHEN  current_sales - AVG(current_sales) OVER(PARTITION BY product_name) < 0 THEN 'Below Average'
           ELSE 'Average'
      END average_change,
      LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) previous_year_sales -- Previous year sales
  FROM yearly_performance_sales
  ORDER BY product_name, order_year;


-- Step 4: Analyze yearly performance of products by comparing their sales 
-- to the average sales of the product and previous year's sales
WITH yearly_performance_sales AS
(
SELECT
  YEAR(f.order_date) AS order_year,
  p.product_name,
  SUM(f.sales_amount) AS current_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY
  YEAR(f.order_date),
  p.product_name
  ) 
  SELECT
      order_year,
      product_name,
      current_sales,
      AVG(current_sales) OVER(PARTITION BY product_name) AS avg_sales,
      current_sales - AVG(current_sales) OVER(PARTITION BY product_name) AS diff_average,
      CASE WHEN  current_sales - AVG(current_sales) OVER(PARTITION BY product_name) > 0 THEN 'Above Average'
           WHEN  current_sales - AVG(current_sales) OVER(PARTITION BY product_name) < 0 THEN 'Below Average'
           ELSE 'Average'
      END average_change,
      -- YEAR OVER YEAR ANALYSIS
      LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) previous_year_sales,
      current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) diff_previous_year,
      CASE WHEN  current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increase'
           WHEN  current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decline'
           ELSE 'No Change'
      END previous_year_change
  FROM yearly_performance_sales
  ORDER BY product_name, order_year;


------------------------------------------------
          -- PART-T0T-WHOLE ANALYSIS
------------------------------------------------

/* Part-to-whole analysis: summarize sales by category, 
   compute overall sales, and show each category's percentage of total */

WITH category_sales AS
(
    SELECT
        category,
        SUM(sales_amount) AS total_sales --  Adds up all sales for each category
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_products p
    ON p.product_key = f.product_key
    GROUP BY category
)
SELECT
    category,
    total_sales,
    SUM(total_sales) OVER () AS overall_sales, -- Compute overall sales with a window function
    CONCAT(ROUND((CAST(total_sales AS FLOAT) / SUM(total_sales) OVER ()) * 100, 2), '%') AS percentage_of_total -- CONCAT: Adds % sign, CAST: Converst to FLOAT
FROM category_sales
ORDER BY total_sales DESC;


--------------------------------------------------------
-- DATA SEGMENTATION ANALYSIS
--------------------------------------------------------

/* Segment products into cost ranges and
   count how many products fall into each segment */

-- Step 1: Segment products into cost range
SELECT
        product_key,
        product_name,
        cost,
        CASE 
            WHEN cost < 100 THEN 'Below 100'
            WHEN cost BETWEEN 100 AND 500 THEN '100-500'
            WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS cost_range
    FROM gold.dim_products;


-- Step 2: Count how many products fall into each segment using a CTE
WITH product_segments AS
(
    SELECT
        product_key,
        product_name,
        cost,
        CASE 
            WHEN cost < 100 THEN 'Below 100'
            WHEN cost BETWEEN 100 AND 500 THEN '100-500'
            WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS cost_range
    FROM gold.dim_products
)
SELECT
    cost_range,
    COUNT(product_key) AS product_count
FROM product_segments
GROUP BY cost_range
ORDER BY product_count DESC;


/* Group customers into three segments based on their spending behavior:
     - VIP:     At least 12 months of history AND spending > 5000
     - Regular: At least 12 months of history AND spending <= 5000
     - New:     Customer lifespan less than 12 months
   Then count how many customers fall into each segment.
*/

-- Step 1: Calculate total spending (total sales), first_order and last_order
SELECT
    c.customer_key,
    SUM(f.sales_amount) AS total_spending,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON f.customer_key = c.customer_key
GROUP BY c.customer_key;


-- Calculate the lifespan in months (we will derive a new measure from the dimension order_date
-- in order later to derive from this new measure a new dimension. Dimension => Measure => New Dimension
SELECT
    c.customer_key,
    SUM(f.sales_amount) AS total_spending,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order,
    DATEDIFF(month, MIN(order_date),  MAX(order_date)) AS lifespan
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON f.customer_key = c.customer_key
GROUP BY c.customer_key;


-- Step 3: Segment customers into 3 groups based on their spending using a CTE
WITH customers_spendings AS
(
    SELECT
        c.customer_key,
        SUM(f.sales_amount) AS total_spending,
        MIN(order_date) AS first_order,
        MAX(order_date) AS last_order,
        DATEDIFF(month, MIN(order_date),  MAX(order_date)) AS lifespan
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_customers c
    ON f.customer_key = c.customer_key
    GROUP BY c.customer_key
)
SELECT
customer_key,
total_spending,
lifespan,
CASE WHEN total_spending > 5000 AND lifespan >= 12 THEN 'VIP'
     WHEN total_spending <= 5000 AND lifespan >= 12 THEN 'Regular'
     ELSE 'New'
END customer_segement
FROM customers_spendings


-- Step 4: Count how many customers fall into each segment using a SUBQUERY
WITH customers_spendings AS -- This is a CTE
(
    SELECT
        c.customer_key,
        SUM(f.sales_amount) AS total_spending,
        MIN(order_date) AS first_order,
        MAX(order_date) AS last_order,
        DATEDIFF(month, MIN(order_date),  MAX(order_date)) AS lifespan
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_customers c
    ON f.customer_key = c.customer_key
    WHERE order_date IS NOT NULL
    GROUP BY c.customer_key
) -- End of CTE
SELECT  -- This is a Subquery
    customer_segement,
    COUNT(customer_key) AS total_customers
FROM 
    (  -- End of Subquery
    SELECT  -- This is the outer query
    customer_key,
    CASE WHEN total_spending > 5000 AND lifespan >= 12 THEN 'VIP'
         WHEN total_spending <= 5000 AND lifespan >= 12 THEN 'Regular'
         ELSE 'New'
    END customer_segement
FROM customers_spendings)t
GROUP BY customer_segement
ORDER BY total_customers DESC; --End of outer query

/*
===============================================================================
BUILDING CUSTOMER REPORT
===============================================================================

Purpose:
 - This report consolidates key customer metrics and behaviors

Highlights:
1. Gathers essential fields such as names, ages, and transaction details.
2. Segments customers into categories (VIP, Regular, New) and age groups.
3. Aggregates customer-level metrics:
   - total orders
   - total sales
   - total quantity purchased
   - total products
   - lifespan (in months)
4. Calculates valuable KPIs:
   - recency (months since last order)
   - average order value
   - average monthly spend

*/

-- Step 1: Base query retrieves all core columns
SELECT
    f.order_number,
    f.product_key,
    f.order_date,
    f.sales_amount,
    f.quantity,
    c.customer_key,
    c.customer_number,
    c.first_name,
    c.last_name,
    c.birthdate
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key = f.customer_key;

-- Step 2: Combine first_name and last_name into customer_name
SELECT
    f.order_number,
    f.product_key,
    f.order_date,
    f.sales_amount,
    f.quantity,
    c.customer_key,
    c.customer_number,
    CONCAT(c.first_name, ' ', c.last_name) customer_name,
    c.birthdate
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key = f.customer_key;

-- Step 3: Convert customers birthdate into age
SELECT
    f.order_number,
    f.product_key,
    f.order_date,
    f.sales_amount,
    f.quantity,
    c.customer_key,
    c.customer_number,
    CONCAT(c.first_name, ' ', c.last_name) customer_name,
    DATEDIFF(YEAR, c.birthdate, GETDATE()) age
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key = f.customer_key
WHERE order_date IS NOT NULL;

--------------------------------------------------------
          -- Step 4: ALL IN ONE  FINAL STEP
--------------------------------------------------------
IF OBJECT_ID('gold.report_customers', 'V') IS NOT NULL
    DROP VIEW gold.report_customers;
GO

CREATE VIEW gold.report_customers AS
WITH base_query AS                                             -- First CTE
-- Retrieves all core columns from tables
(
    SELECT
        f.order_number,
        f.product_key,
        f.order_date,
        f.sales_amount,
        f.quantity,
        c.customer_key,
        c.customer_number,
        CONCAT(c.first_name, ' ', c.last_name) customer_name,  -- Combine first_name and last_name into customer_name
        DATEDIFF(YEAR, c.birthdate, GETDATE()) age             -- Convert customers birthdate into age
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_customers c
    ON c.customer_key = f.customer_key
    WHERE order_date IS NOT NULL) 
    
    ,customer_aggregations AS (                                -- Second CTE
-- Customer aggregations: summarizes key metrics at customer level
SELECT
    customer_key,
    customer_number,
    customer_name,
    age,
    COUNT(DISTINCT order_number) AS total_orders,
    SUM(sales_amount) AS total_sales,
    SUM(quantity) AS total_quantity,
    COUNT(DISTINCT product_key) AS total_products,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    DATEDIFF(month, MIN(order_date), MAX(order_date)) AS lifespan
FROM base_query
GROUP BY 
    customer_key,
    customer_number,
    customer_name,
    age
)
SELECT                                                                           -- Outer query
    customer_key,
    customer_number,
    customer_name,
    age,
    CASE
        WHEN age < 20 THEN 'Teenager'
        WHEN age BETWEEN 20 AND 35 THEN 'Young'
        WHEN age BETWEEN 36 AND 55 THEN 'Middle age'
        ELSE 'Eldely'
    END AS age_group,
    CASE WHEN total_sales > 5000 AND lifespan >= 12 THEN 'VIP'
         WHEN total_sales <= 5000 AND lifespan >= 12 THEN 'Regular'
         ELSE 'New'
    END customer_segment,
    last_order_date,
    -- Calculate recency (months since last order)
    DATEDIFF(month, last_order_date, GETDATE()) AS recency,
    total_orders,
    total_sales,
    total_quantity,
    total_products,
    lifespan,
    -- Calculate the average order value = total sales / total number of orders
    CASE WHEN total_orders = 0 THEN 0     -- HERE WE USE CASE WHEN STATEMENT IN CASE TOTAL ORDERS = 0
         ELSE total_sales / total_orders 
    END AS avg_order_value,
    -- Compute the average monthly spend = total sales / total number of months
    CASE WHEN lifespan = 0 THEN total_sales  -- For the lifespan = 0, avg_monthly_spend should be = total_sales because the customer is active less than a month 
         ELSE total_sales / lifespan 
    END AS avg_monthly_spend
FROM customer_aggregations;


--------------------------------------------------------------------------------
          -- DERIVING BUSINESS INSIGHTS FROM OUR gold.report_customers
--------------------------------------------------------------------------------

-- Summarize customer distribution and total sales by age group
SELECT
    age_group,
    COUNT(customer_number) AS total_customers,
    SUM(total_sales) AS total_sales
FROM gold.report_customers
GROUP BY age_group;

-- Summarize customer distribution and total sales by customer segment
SELECT
    customer_segment,
    COUNT(customer_number) AS total_customers,
    SUM(total_sales) AS total_sales
FROM gold.report_customers
GROUP BY customer_segment;

/*
============================================================
                 BUILDING PRODUCT REPORT
============================================================

Purpose:
- This report consolidates key product metrics and behaviors.

Highlights:
1. Gathers essential fields such as product name, category, subcategory, and cost.
2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
3. Aggregates product-level metrics:
   - total orders
   - total sales
   - total quantity sold
   - total customers (unique)
   - lifespan (in months)
4. Calculates valuable KPIs:
   - recency (months since last sale)
   - average order revenue (AOR)
   - average monthly revenue
============================================================
*/
IF OBJECT_ID('gold.report_products', 'V') IS NOT NULL
    DROP VIEW gold.report_products;
GO

CREATE VIEW gold.report_products AS
WITH base_query AS (
    /*--------------------------------------------------------------
    1) Base Query: Retrieves core columns from fact_sales and dim_products
    --------------------------------------------------------------*/
    SELECT
        f.order_number,
        f.order_date,
        f.customer_key,
        f.sales_amount,
        f.quantity,
        p.product_key,
        p.product_name,
        p.category,
        p.subcategory,
        p.cost
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_products p
    ON f.product_key = p.product_key
    WHERE order_date IS NOT NULL  -- only consider valid sales dates
),
product_aggregations AS (
    /*---------------------------------------------------------------
    2) Product Aggregations: Summarizes key metrics at the product level
    ---------------------------------------------------------------*/
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        cost,
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan,
        MAX(order_date) AS last_sale_date,
        COUNT(DISTINCT order_number) AS total_orders,
        COUNT(DISTINCT customer_key) AS total_customers,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        ROUND(AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity, 0)), 1) AS avg_selling_price
    FROM base_query
    GROUP BY
        product_key,
        product_name,
        category,
        subcategory,
        cost
)
/* 
---------------------------------------------------------------
3) Final Query: Combines all product results into one output
---------------------------------------------------------------*/
SELECT
    product_key,
    product_name,
    category,
    subcategory,
    cost,
    last_sale_date,
    DATEDIFF(MONTH, last_sale_date, GETDATE()) AS recency_in_months,
    CASE
        WHEN total_sales > 50000 THEN 'High-Performer'
        WHEN total_sales >= 10000 THEN 'Mid-Range'
        ELSE 'Low-Performer'
    END AS product_segment,
    lifespan,
    total_orders,
    total_sales,
    total_quantity,
    total_customers,
    avg_selling_price,
    -- Average Order Revenue (AOR)
    CASE
        WHEN total_orders = 0 THEN 0
        ELSE total_sales / total_orders
    END AS avg_order_revenue,
-- Average Monthly Revenue
CASE
    WHEN lifespan = 0 THEN total_sales
    ELSE total_sales / lifespan
END AS avg_monthly_revenue
FROM product_aggregations;


