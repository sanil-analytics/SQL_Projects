USE sales_performance_2027;
-- sales_data file
-- Verify data type of each column
DESCRIBE sales_data;

-- 1. row counts and duplicate orders
SELECT COUNT(*) AS total_rows,COUNT(DISTINCT Order_ID) AS unique_orders, COUNT(*)-COUNT(DISTINCT Order_ID) as duplicate_rows FROM sales_data;

-- 2. missing values in key columns
SELECT SUM(Order_ID IS NULL OR Order_ID ="") AS missing_order_id,
	   SUM(Order_Date IS NULL OR Order_Date="") AS miising_order_date,
       SUM(Customer_ID IS NULL OR Customer_ID="") AS missing_cust_id,
       SUM(Region IS NULL OR Region="") AS missing_region,
       SUM(Quantity IS NULL OR Quantity="") as missing_quantity,
       SUM(Unit_Price IS NULL OR Unit_Price ="") AS missing_unit_price,
       SUM(Sales_Amount IS NULL OR Sales_Amount="") AS missing_sales_amount,
       SUM(Profit IS NULL OR Profit="") AS missing_profit FROM sales_data;
       
-- 3. Order Dates that will not convert (these rows drop out of report)
SELECT Order_ID,Order_Date FROM sales_data WHERE STR_TO_DATE(Order_Date,"%d-%m-%Y") IS NULL;

-- 4. Zero or negative amounts and quantities
SELECT SUM(Quantity <=0) AS quantity,
	   SUM(Unit_Price <=0) AS unit_price,
       SUM(Discount_pct <0) AS discount_pct,
       SUM(Sales_Amount <=0) AS sales_amount FROM sales_data;
       
-- 5. Region name with inconstent spelling, spacing, or capitalization
SELECT Region, LENGTH(Region) as name_length, COUNT(*) AS row_count FROM sales_data GROUP BY Region ORDER BY region ASC;

-- 6. Reconciliation - unique order and sales amount by year
SELECT DATE_FORMAT(STR_TO_DATE(Order_Date,"%d-%m-%Y"),"%Y") as year, COUNT(DISTINCT Order_ID) as unique_orders, ROUND(SUM(Sales_Amount),0) AS sales_amount FROM sales_data GROUP BY year ORDER BY year;

-- 7.Review each column for errors, inconsistencies, and incorrect values.
SELECT * FROM sales_data WHERE
Order_ID REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Order_Date REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Customer_ID REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Customer_Segment REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Region REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Product_Category REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Product_Name REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Sales_Person REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Quantity REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Unit_Price REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Discount_Pct REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Sales_Amount REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Cost_Amount REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!"
OR Profit REGEXP "#DIV/0!|#N/A|#NAME?|#NULL!|#NUM!|#REF!|#VALUE!|#SPILL!|#CALC!|#FIELD!|#BLOCKED!|#UNKNOWN!";