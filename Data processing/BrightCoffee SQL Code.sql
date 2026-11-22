SELECT *
FROM retails.sales.brightcoffee
LIMIT 10;

---Check all columns are in the correct format
SELECT 
        transaction_id,
        unit_price,
        CAST(REPLACE(unit_price,',','.')AS DOUBLE)AS unit_price
FROM retails.sales.brightcoffee;

SELECT 
        --date_format(transaction_time,'HH:mm:ss')AS trans_time
        CAST(transaction_time AS TIMESTAMP) AS trans_time
FROM retails.sales.brightcoffee;
 
---Check that the time column is in the right format
SELECT
    DATE_FORMAT(
        TO_TIMESTAMP(transaction_time, 'H:mm:ss'),
        'HH:mm:ss'
    ) AS trans_time
FROM retails.sales.brightcoffee;

---Check the number of Records
SELECT 
  COUNT(*)total_records
FROM retails.sales.brightcoffee;

---Check for duplicates (It must be a on a row-basis, and not column-basis)
SELECT 
  COUNT(*) AS duplicate_count
FROM retails.sales.brightcoffee
GROUP BY ALL
HAVING COUNT(*) > 1;

---Check for NULL values
SELECT* 
FROM retails.sales.brightcoffee
WHERE transaction_id IS NULL OR transaction_date IS NULL OR transaction_time IS NULL OR transaction_qty IS NULL OR store_id IS NULL OR store_location IS NULL OR product_id IS NULL OR unit_price IS NULL OR product_category IS NULL OR product_type IS NULL OR product_detail IS NULL;-- No NULL values

--- Verify that all prices are valid
SELECT *
FROM retails.sales.brightcoffee
WHERE CAST(REPLACE(unit_price, ',', '.') AS DOUBLE) <= 0;

-- Check for invalid quantities
SELECT *
FROM retails.sales.brightcoffee
WHERE transaction_qty <= 0;

--Create Revenue Column
SELECT
    transaction_id,
    transaction_qty,
    CAST(REPLACE(unit_price, ',', '.') AS DOUBLE) AS unit_price,
    transaction_qty *
    CAST(REPLACE(unit_price, ',', '.') AS DOUBLE) AS revenue
FROM retails.sales.brightcoffee;

---Create Time Bucket
SELECT
    transaction_time,
    CASE
        WHEN transaction_time BETWEEN '06:00:00' AND '11:59:59' THEN 'Morning'
        WHEN transaction_time BETWEEN '12:00:00' AND '16:59:59' THEN 'Afternoon'
        WHEN transaction_time BETWEEN '17:00:00' AND '20:59:59' THEN 'Evening'
        ELSE 'Night'
    END AS time_bucket
FROM retails.sales.brightcoffee;

--- Create Date Dimension
SELECT DISTINCT
    transaction_date,
    MONTHNAME(transaction_date) AS Month_Name,
    MONTH(transaction_date) AS Month_Number,
    DATE_FORMAT(transaction_date, 'yyyy-MM') AS Month_ID,
    DAYNAME(transaction_date) AS Day_Name,
    DAYOFWEEK(transaction_date) AS Day_Number
FROM retails.sales.brightcoffee;
------------------------------------------------------------------------------------------------------------------------

--1. TOTAL REVENUE
SELECT
    SUM(transaction_qty * CAST(REPLACE(unit_price, ',', '.') AS DECIMAL(10,2))) AS Total_Revenue
FROM retails.sales.brightcoffee;

SELECT ----- this shows total revenue per transaction
    transaction_id,
    SUM(transaction_qty * CAST(REPLACE(unit_price, ',', '.') AS DECIMAL(10,2))) AS Total_Revenue
FROM retails.sales.brightcoffee
GROUP BY ALL;

--2. TOTAL REVENUE PER PRODUCT_CATEGORY
SELECT
    product_category,
    SUM(transaction_qty * CAST(REPLACE(unit_price, ',', '.') AS DECIMAL(10,2))) AS Total_Revenue
FROM retails.sales.brightcoffee
GROUP BY ALL;

--3.  TOTAL REVENUE PER PRODUCT_CATEGORY AND PRODUCT DETAILS
SELECT
    product_category,
    product_detail,
    SUM(transaction_qty * CAST(REPLACE(unit_price, ',', '.') AS DECIMAL(10,2))) AS Total_Revenue
FROM retails.sales.brightcoffee
WHERE product_category = 'Coffee'
GROUP BY ALL
ORDER BY product_category;

--4.  TOTAL REVENUE PER PRODUCT_TYPE
SELECT
    product_type,
    SUM(transaction_qty * CAST(REPLACE(unit_price, ',', '.') AS DECIMAL(10,2))) AS Total_Revenue
FROM retails.sales.brightcoffee
GROUP BY ALL;

--5. TOTAL UNITS SOLD
SELECT
    SUM(transaction_qty) AS Total_Units_sold
FROM retails.sales.brightcoffee;


--6. TOTAL REVENUE BY STORE LOCATION
SELECT
    store_location,
    SUM(transaction_qty * CAST(REPLACE(unit_price, ',', '.') AS DECIMAL(10,2))) AS Total_Revenue
FROM retails.sales.brightcoffee
GROUP BY ALL;

--7. TOTAL REVENUE BASED ON THE TIME OF DAY
  --Earliest and latest transaction time
SELECT
    MIN(transaction_time),
    MAX(transaction_time)
FROM retails.sales.brightcoffee;

---6am - 11:59:59 > Morning
---12pm - 16:59:59 > Afternoon
---17pm - 19:59:59 > Evening
---After 20:00 > Night

SELECT
   ---transaction_time,
    ---product_category,
    CASE
        WHEN transaction_time BETWEEN '06:00:00' AND '11:00:59' THEN 'Morning'
        WHEN transaction_time BETWEEN '12:00:00' AND '16:00:59' THEN 'Afternoon'
        WHEN transaction_time BETWEEN '17:00:00' AND '17:59:59' THEN 'Evening'
        ELSE 'Night'
    END AS time_bucket,
SUM(transaction_qty * CAST(REPLACE(unit_price, ',', '.') AS DECIMAL(10,2))) AS Total_Revenue
FROM retails.sales.brightcoffee
GROUP BY ALL;

---- Number of transaction per time bracket
SELECT
   ---transaction_time,
    ---product_category,
    CASE
        WHEN transaction_time BETWEEN '06:00:00' AND '11:00:59' THEN 'Morning'
        WHEN transaction_time BETWEEN '12:00:00' AND '16:00:59' THEN 'Afternoon'
        WHEN transaction_time BETWEEN '17:00:00' AND '17:59:59' THEN 'Evening'
        ELSE 'Night'
    END AS time_bucket,
COUNT(transaction_id)AS Total_Transactions
FROM retails.sales.brightcoffee
GROUP BY ALL;

--8. Date extraction (Month name, Id, day name)

SELECT DISTINCT
    transaction_date,
    MONTHNAME(transaction_date) AS Month_Name,
    MONTH(transaction_date) AS Month_Number,
    DATE_FORMAT(transaction_date, 'yyyy-MM') AS Month_ID,
    DAYNAME(transaction_date) AS Day_Name,
    DAYOFWEEK(transaction_date) AS Day_Number
FROM retails.sales.brightcoffee;

--9 Sale by trend by Month
SELECT
    DAYNAME(transaction_date) AS Day_Name,
    SUM(
        transaction_qty *
        CAST(REPLACE(unit_price, ',', '.') AS DOUBLE)
    ) AS Revenue
FROM retails.sales.brightcoffee
GROUP BY DAYNAME(transaction_date)
ORDER BY Revenue DESC;

--10. Top Selling Product
SELECT
    product_detail,
    SUM(
        transaction_qty *
        CAST(REPLACE(unit_price, ',', '.') AS DOUBLE)
    ) AS Revenue
FROM retails.sales.brightcoffee
GROUP BY product_detail
ORDER BY Revenue DESC
LIMIT 10;

--11. Top selling Product by Quantity
SELECT
    product_detail,
    SUM(transaction_qty) AS Units_Sold
FROM retails.sales.brightcoffee
GROUP BY product_detail
ORDER BY Units_Sold DESC
LIMIT 10;