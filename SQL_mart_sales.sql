-- Create database
CREATE DATABASE IF NOT EXISTS walmartSales;

USE walmartSales;

DROP TABLE sales;

-- Create table
CREATE TABLE sales (
    invoice_id VARCHAR(30) PRIMARY KEY,
    branch VARCHAR(5) NOT NULL,
    city VARCHAR(30) NOT NULL,
    customer_type VARCHAR(30) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    product_line VARCHAR(100) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL,
    tax_pct DECIMAL(6,4) NOT NULL,
    total DECIMAL(12,4) NOT NULL,
    date DATETIME NOT NULL,
    time TIME NOT NULL,
    payment VARCHAR(15) NOT NULL,
    cogs DECIMAL(10,2) NOT NULL,
    gross_margin_pct DECIMAL(11,9),
    gross_income DECIMAL(12,4),
    rating DECIMAL(2,1)
);

-- Data cleaning
SELECT *
FROM sales;

-- Add the time_of_day column
SELECT
	time,
	(CASE
		WHEN `time` BETWEEN "00:00:00" AND "12:00:00" THEN "Morning"
        WHEN `time` BETWEEN "12:01:00" AND "16:00:00" THEN "Afternoon"
        ELSE "Evening"
    END) AS time_of_day
FROM sales;

-- For this to work turn off safe mode temporarily for update
SET SQL_SAFE_UPDATES = 0;

ALTER TABLE sales ADD COLUMN time_of_day VARCHAR(20);

UPDATE sales
SET time_of_day = (
	CASE
		WHEN `time` BETWEEN "00:00:00" AND "12:00:00" THEN "Morning"
        WHEN `time` BETWEEN "12:01:00" AND "16:00:00" THEN "Afternoon"
        ELSE "Evening"
    END
);


-- Add day_name column
SELECT
	date,
	DAYNAME(date)
FROM sales;

ALTER TABLE sales ADD COLUMN day_name VARCHAR(10);

UPDATE sales
SET day_name = DAYNAME(date);


-- Add month_name column
SELECT
	date,
	MONTHNAME(date)
FROM sales;

ALTER TABLE sales ADD COLUMN month_name VARCHAR(10);

UPDATE sales
SET month_name = MONTHNAME(date);

-- ---------------------------- Generic ------------------------------
-- --------------------------------------------------------------------
-- How many unique cities does the data have?
SELECT 
	DISTINCT city
FROM sales;
-- There are 3 cities that data have : Yangon, Naypyitaw and Mandalay


-- In which city is each branch?
SELECT 
	DISTINCT city,
    branch
FROM sales;
-- Mandalay : A ; Naypyitaw : C ; Mandalay : B

-- ---------------------------- Product -------------------------------
-- --------------------------------------------------------------------

-- How many unique product lines does the data have?
SELECT
	DISTINCT product_line
FROM sales;
-- There are 6 products

-- What is the most selling product line
SELECT
	SUM(quantity) as qty,
    product_line
FROM sales
GROUP BY product_line
ORDER BY qty DESC;
-- The most selling product is Electronic accessories with 961 product sales

-- What month had the largest COGS?
SELECT
	month_name AS month,
	SUM(cogs) AS cogs
FROM sales
GROUP BY month_name 
ORDER BY cogs;
-- February is the month which had largest COGS

-- What product line had the largest revenue?
SELECT
	product_line,
	SUM(total) as total_revenue
FROM sales
GROUP BY product_line
ORDER BY total_revenue DESC;
-- Food and beverages had the largest revenue with $56144.84

-- What product line had the largest VAT?
SELECT
	product_line,
	AVG(tax_pct) as avg_tax
FROM sales
GROUP BY product_line
ORDER BY avg_tax DESC;
-- The product line had the largest VAT is Home and lifestyle with $16

-- Fetch each product line and add a column to those product 
-- line showing "Good", "Bad". Good if its greater than average sales

SELECT 
	AVG(quantity) AS avg_qnty
FROM sales;
-- AVG sales per quantity is 5.5

SELECT
	product_line,
	CASE
		WHEN AVG(quantity) > 5.5 THEN "Good"
        ELSE "Bad"
    END AS remark
FROM sales
GROUP BY product_line;


-- Which branch sold more products than average product sold?
SELECT 
	branch, 
    SUM(quantity) AS qnty
FROM sales
GROUP BY branch
HAVING SUM(quantity) > (SELECT AVG(quantity) FROM sales);

-- What is the most common product line by gender
SELECT
	gender,
    product_line,
    COUNT(gender) AS total_cnt
FROM sales
GROUP BY gender, product_line
ORDER BY total_cnt DESC;
-- Most product line by female is Fashion accessories and by male is Health and beauty.

-- What is the average rating of each product line
SELECT
	ROUND(AVG(rating), 2) as avg_rating,
    product_line
FROM sales
GROUP BY product_line
ORDER BY avg_rating DESC;
-- First place of avg_rating is Food and beverages with 7.11 and next is Fashion accessories with 7.03

-- Worst performing product line
SELECT
    product_line,
    SUM(total) AS revenue
FROM sales
GROUP BY product_line
ORDER BY revenue
LIMIT 3;
-- There are Health and beauty, Electronic accessories and Home and lifestyle that we consider to have better promotion

-- -------------------------- Customers -------------------------------
-- --------------------------------------------------------------------

-- How many unique customer types does the data have?
SELECT
	DISTINCT customer_type
FROM sales;
-- There are two group : Normal and Member

-- How many unique payment methods does the data have?
SELECT
	DISTINCT payment
FROM sales;
-- There are 3 payment method : Credit card, Ewallet, Cash

-- What is the most common customer type?
SELECT
	customer_type,
	count(*) AS count
FROM sales
GROUP BY customer_type
ORDER BY count DESC;
-- Customer type with number of Normal is 499 and Member is 496.


-- What is the gender of most of the customers?
SELECT
	gender,
	COUNT(*) as gender_cnt
FROM sales
GROUP BY gender
ORDER BY gender_cnt DESC;
-- Male is 498 and female is 497

-- What is the gender distribution per branch?
SELECT
	gender,
	COUNT(*) as gender_cnt
FROM sales
WHERE branch = "C"
GROUP BY gender
ORDER BY gender_cnt DESC;


-- Which time of the day do customers give most ratings?
SELECT
	time_of_day,
	AVG(rating) AS avg_rating
FROM sales
GROUP BY time_of_day
ORDER BY avg_rating DESC;
-- Looks like time of the day does not really affect the rating


-- Which time of the day do customers give most ratings per branch?
SELECT
	time_of_day,
	AVG(rating) AS avg_rating
FROM sales
WHERE branch = "A"
GROUP BY time_of_day
ORDER BY avg_rating DESC;
-- Change WHERE branch = "B" and WHERE branch = "C" to see others branch 
-- Branch A and C are doing well in ratings, branch B needs to do a more to get better ratings.

-- Which day fo the week has the best avg ratings?
SELECT
	day_name,
	AVG(rating) AS avg_rating
FROM sales
GROUP BY day_name 
ORDER BY avg_rating DESC;
-- Mon, Tue and Friday are the top best days for good ratings

-- Which day of the week has the best average ratings per branch?
SELECT 
    day_name,
    AVG(rating) AS avg_rating
FROM sales
WHERE branch = "A"
GROUP BY day_name
ORDER BY avg_rating DESC;
-- Branch C has the best average ratings on Saturday with 7.22 when branch A is 7.31 on Friday


-- --------------------------------------------------------------------
-- ---------------------------- Revenue & Sales  ----------------------
-- --------------------------------------------------------------------

-- What is the total revenue by month
SELECT
	month_name AS month,
	SUM(total) AS total_revenue
FROM sales
GROUP BY month_name 
ORDER BY total_revenue;
-- Febuary leads with 95727.3765 while March and January are 108867.1500 and 116291.8680, respectively

-- Number of sales made in each time of the day per weekday 
SELECT
	time_of_day,
	COUNT(*) AS total_sales
FROM sales
WHERE day_name = "Sunday"
GROUP BY time_of_day 
ORDER BY total_sales DESC;
-- Evenings experience most sales, the stores are filled during the evening hours

-- Which day of the week generates the most revenue? 
SELECT 
	day_name,
    ROUND(SUM(total),2) AS total_revenue_from_day
FROM sales
GROUP BY day_name
ORDER BY  total_revenue_from_day DESC;
-- Most revenue day of the week is Saturday because it's weekend.

-- What is the city with the largest revenue?
SELECT
	branch,
	city,
	SUM(total) AS total_revenue
FROM sales
GROUP BY city, branch 
ORDER BY total_revenue;
-- Mandalay is the city with the largest revenue with $104534.61

-- Which of the customer types brings the most revenue?
SELECT
	customer_type,
	SUM(total) AS total_revenue
FROM sales
GROUP BY customer_type
ORDER BY total_revenue DESC;
-- Member customer brings the most revenue with 163625.1015 but Normal customer behind closely with 157261.2930
--  which we should consider normal customer to be our potential member customer to make better marketing plan in future

-- Which city has the largest tax/VAT percent?
SELECT
	city,
    ROUND(AVG(tax_pct), 2) AS avg_tax_pct
FROM sales
GROUP BY city 
ORDER BY avg_tax_pct DESC;
-- Naypyitaw has the largest tax percent is 16.09

-- Which customer type pays the most in VAT?
SELECT
	customer_type,
	AVG(tax_pct) AS total_tax
FROM sales
GROUP BY customer_type
ORDER BY total_tax DESC;
-- Member customer has to pay more in VAT with 15.61% while normal have almost same with 15.09%

-- What is the average transaction value per branch?
SELECT 
	branch,
    ROUND(AVG(total),2) AS avg_transaction
FROM sales
GROUP BY branch
ORDER BY avg_transaction;
-- 
-- Which branch generates the highest average revenue per sale?
SELECT
    branch,
    ROUND(AVG(total),2) AS avg_sale_value
FROM sales
GROUP BY branch
ORDER BY avg_sale_value DESC;
-- Branch C generates the highest average revenue per sale with $337.89

-- What is the busiest time of day for each branch?
SELECT 
    branch, time_of_day, COUNT(*) AS total_sales
FROM
    sales
GROUP BY branch , time_of_day
ORDER BY branch , total_sales DESC;
-- The busiest time of day for branch A,B,C is Evening because that time people off-work

-- Rank branches by total revenue
SELECT
    branch,
    SUM(total) AS revenue,
    RANK() OVER (ORDER BY SUM(total) DESC) AS revenue_rank
FROM sales
GROUP BY branch;
-- Branch C is rank 1 with $110490.7755 in revenue behind that are branch A and branch B.

-- Top selling product line per city
SELECT 
	city,
    product_line,
    SUM(quantity) AS total_quantity
FROM sales
GROUP BY city, product_line
ORDER BY city, total_quantity DESC;
-- Top selling product by Mandalay city with 320 sales on Health and beauty, Naypyitaw city with 369 sales on Food and beverages
-- and Yangon city with 371 sales on Home and lifestyle.

-- Revenue contribution percentage by product line
SELECT
    product_line,
    SUM(total) AS revenue,
    ROUND(
        SUM(total) * 100 /
        (SELECT SUM(total) FROM sales),
        2
    ) AS revenue_percentage
FROM sales
GROUP BY product_line
ORDER BY revenue DESC;
-- Food and beverages have most revenue percentage with 17.5% after that is Fashion accessories with 16.92%
-- --------------------------------------------------------------------
-- --------------------------------------------------------------------
