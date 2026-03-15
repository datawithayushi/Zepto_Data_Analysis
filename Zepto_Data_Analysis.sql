-- =========================================================
-- ZEPTO DATA ANALYSIS PROJECT
-- Exploratory Data Analysis using PostgreSQL
-- =========================================================


-- =========================================================
-- 1. CREATE TABLE
-- Creating table structure for Zepto dataset
-- =========================================================

CREATE TABLE zepto (
  sku_id SERIAL PRIMARY KEY,
  category VARCHAR(120),
  name VARCHAR(150) NOT NULL,
  mrp NUMERIC(8,2),
  discountPercent NUMERIC(5,2),
  availableQuantity INTEGER,
  discountedSellingPrice NUMERIC(8,2),
  weightInGms INTEGER,
  outOfStock BOOLEAN,
  quantity INTEGER
);


-- =========================================================
-- 2. BASIC DATA EXPLORATION
-- Understanding dataset structure
-- =========================================================

-- Total number of rows in dataset
SELECT COUNT(*) FROM zepto;

-- View sample records
SELECT * FROM zepto
LIMIT 10;


-- =========================================================
-- 3. DATA QUALITY CHECK
-- Checking for NULL values across all columns
-- =========================================================

SELECT *
FROM zepto
WHERE name IS NULL OR
      category IS NULL OR
      mrp IS NULL OR
      discountPercent IS NULL OR
      availableQuantity IS NULL OR
      discountedSellingPrice IS NULL OR
      weightInGms IS NULL OR
      outOfStock IS NULL OR
      quantity IS NULL;


-- =========================================================
-- 4. UNDERSTANDING PRODUCT CATEGORIES
-- Business Question: What product categories exist in the dataset?
-- =========================================================

SELECT DISTINCT category
FROM zepto
ORDER BY category;


-- =========================================================
-- 5. PRODUCT AVAILABILITY ANALYSIS
-- Business Question: Which products are in stock vs out of stock?
-- =========================================================

SELECT name,
       CASE
           WHEN outOfStock IS TRUE THEN 'Not Available'
           ELSE 'Available'
       END AS stock_check
FROM zepto;


-- Count of in-stock vs out-of-stock products
SELECT outOfStock, COUNT(*)
FROM zepto
GROUP BY outOfStock;


-- =========================================================
-- 6. DUPLICATE PRODUCT CHECK
-- Business Question: Which product names appear multiple times?
-- =========================================================

SELECT name, COUNT(sku_id)
FROM zepto
GROUP BY name
HAVING COUNT(sku_id) > 1;


-- =========================================================
-- 7. DATA CLEANING
-- Removing invalid product records
-- =========================================================

-- Identify products with price equal to 0
SELECT name, mrp
FROM zepto
WHERE mrp = 0;

-- Remove products with invalid price
DELETE FROM zepto
WHERE mrp = 0;


-- =========================================================
-- 8. DATA TRANSFORMATION
-- Converting price values from paise to rupees
-- =========================================================

SELECT name, mrp, discountedSellingPrice
FROM zepto;

UPDATE zepto
SET mrp = mrp/100.0,
    discountedSellingPrice = discountedSellingPrice/100.0;


-- =========================================================
-- 9. TOP DISCOUNTED PRODUCTS
-- Business Question: Which products offer the highest discounts?
-- =========================================================

SELECT DISTINCT name, mrp, discountPercent
FROM zepto
ORDER BY discountPercent DESC
LIMIT 10;


-- =========================================================
-- 10. EXPENSIVE OUT-OF-STOCK PRODUCTS
-- Business Question: Which high-value products are currently unavailable?
-- =========================================================

SELECT DISTINCT name,
       outOfStock,
       (mrp - (mrp - discountedSellingPrice)) AS sellingPrice
FROM zepto
WHERE outOfStock IS TRUE
ORDER BY sellingPrice DESC
LIMIT 10;


-- =========================================================
-- 11. CATEGORY REVENUE POTENTIAL
-- Business Question: Which product categories generate the most revenue?
-- =========================================================

SELECT category,
       SUM(discountedSellingPrice * availableQuantity) AS revenue
FROM zepto
GROUP BY category;


-- =========================================================
-- 12. HIGH PRICE LOW DISCOUNT PRODUCTS
-- Business Question: Which expensive products have low discounts?
-- =========================================================

SELECT DISTINCT name, mrp, discountPercent
FROM zepto
WHERE mrp > 500 AND discountPercent < 10
ORDER BY mrp DESC, discountPercent DESC;


-- =========================================================
-- 13. AVERAGE DISCOUNT BY CATEGORY
-- Business Question: Which categories offer the highest average discounts?
-- =========================================================

SELECT category,
       AVG(discountPercent) AS avg_discount
FROM zepto
GROUP BY category
ORDER BY avg_discount DESC;


-- =========================================================
-- 14. PRICE PER GRAM ANALYSIS
-- Business Question: Which products are most expensive per gram?
-- =========================================================

SELECT name,
       weightInGms,
       discountedSellingPrice,
       ROUND(discountedSellingPrice / weightInGms, 2) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100;


-- =========================================================
-- 15. PRODUCT WEIGHT CATEGORY
-- Business Question: How can products be classified by weight?
-- =========================================================

SELECT DISTINCT name,
       weightInGms,
       CASE
           WHEN weightInGms < 1000 THEN 'Low'
           WHEN weightInGms < 5000 THEN 'Medium'
           ELSE 'Bulk'
       END AS quantity_category
FROM zepto
ORDER BY quantity_category;


-- =========================================================
-- 16. TOTAL INVENTORY WEIGHT BY CATEGORY
-- Business Question: Which categories hold the largest inventory weight?
-- =========================================================

SELECT category,
       SUM((weightInGms * availableQuantity) / 1000.0) AS total_weight
FROM zepto
GROUP BY category
ORDER BY total_weight;