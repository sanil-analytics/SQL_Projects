USE sales_analysis;

WITH monthly_sales AS (SELECT DATE_FORMAT(STR_TO_DATE(Order_Date,"%d-%m-%Y"),"%b-%y") as month_year,
SUM(Sales_Amount) as sales,
COUNT(DISTINCT Order_ID) as orders,
COUNT(DISTINCT Customer_ID) as customers,
SUM(Profit) as profit
FROM sales_data
WHERE YEAR(STR_TO_DATE(Order_Date,"%d-%m-%Y"))=2026
GROUP BY month_year),

monthly_target AS (SELECT DATE_FORMAT(STR_TO_DATE(CONCAT("01-",LPAD(Month,2,"0"),"-",YEAR),"%d-%m-%Y"),"%b-%y") as month_year,
SUM(Target_Revenue) as target
FROM sales_targets
GROUP BY month_year),

report AS (SELECT s.month_year,t.target,ROUND(s.sales,0) as sales,ROUND(s.sales/NULLIF(t.target,0)*100,2) as achievement_pct,
ROUND(s.sales-t.target,0) as varience, s.orders, s.customers, ROUND(s.profit/NULLIF(s.sales,0)*100,2) AS profit_margin,
ROUND(s.sales/NULLIF(s.orders,0),0) AS avg_sales_per_order,ROUND(SUM(s.sales) OVER(ORDER BY STR_TO_DATE(CONCAT("01","-",s.month_year),"%d-%b-%Y")),0) AS running_ytd_sales,
ROUND((s.sales - LAG(s.sales) OVER (ORDER BY STR_TO_DATE(CONCAT("01","-",s.month_year),"%d-%b-%Y")))/
LAG(s.sales) OVER (ORDER BY STR_TO_DATE(CONCAT("01","-",s.month_year),"%d-%b-%Y"))*100,2) AS mom_growth,
0 AS total, STR_TO_DATE(CONCAT("01","-",s.month_year),"%d-%b-%Y") as month_date
FROM monthly_sales as s
JOIN monthly_target as t ON s.month_year = t.month_year

UNION ALL
SELECT "Total", SUM(t.target), ROUND(SUM(s.sales),0),ROUND(SUM(s.sales)/NULLIF(SUM(t.target),0)*100,2),
ROUND(SUM(s.sales)-SUM(t.target),0),SUM(s.orders),(SELECT COUNT(DISTINCT Customer_ID) FROM sales_data WHERE YEAR(STR_TO_DATE(Order_Date,"%d-%m-%Y"))=2026),
ROUND(SUM(s.profit)/NULLIF(SUM(s.sales),0)*100,2),ROUND(SUM(s.sales)/SUM(s.orders),0),NULL,NULL,1,NULL
FROM monthly_sales as s
JOIN monthly_target as t on s.month_year = t.month_year)

SELECT month_year,target,sales,CONCAT(FORMAT(achievement_pct,2),"%"),varience,orders,customers,CONCAT(FORMAT(profit_margin,2),"%"),avg_sales_per_order,running_ytd_sales,
CONCAT(FORMAT(mom_growth,2),"%")
FROM report
ORDER BY total,month_date;