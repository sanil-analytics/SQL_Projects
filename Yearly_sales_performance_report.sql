USE sales_analysis;
WITH yearly_sales AS (SELECT DATE_FORMAT(STR_TO_DATE(Order_Date,"%d-%m-%Y"),"%Y") as yearly,
SUM(Sales_Amount) as sales,
COUNT(DISTINCT Order_ID) as orders,
COUNT(DISTINCT Customer_ID) as customers,
SUM(Profit) as profit
FROM sales_data
GROUP BY yearly),

yearly_target AS (SELECT Year as yearly,
SUM(Target_Revenue) as target
FROM sales_targets
GROUP BY yearly),

report AS (SELECT
s.yearly as year,t.target,ROUND(s.sales,0) as sales,ROUND(s.sales/NULLIF(t.target,0)*100,2) as achievement_pct,
ROUND(s.sales-t.target,0) as varience, s.orders, s.customers, ROUND(s.profit/NULLIF(s.sales,0)*100,2) AS profit_margin,
ROUND(s.sales/NULLIF(s.orders,0),0) AS avg_sales_per_order,ROUND(SUM(s.sales) OVER(ORDER BY s.yearly),0) AS running_yearly_sales,
ROUND((s.sales - LAG(s.sales) OVER (ORDER BY s.yearly))/(LAG(s.sales) OVER (ORDER BY s.yearly))*100,2) AS yoy_growth,
0 as total,s.yearly as year_sorting

FROM yearly_sales as s
JOIN yearly_target as t ON s.yearly = t.yearly

UNION ALL
SELECT "Total",SUM(t.target),ROUND(SUM(s.sales)),ROUND(SUM(s.sales)/NULLIF(SUM(t.target),0)*100,2),ROUND(SUM(s.sales)-SUM(t.target),0),
SUM(orders),(SELECT COUNT(DISTINCT Customer_ID) FROM sales_data),
ROUND(SUM(s.profit)/NULLIF(SUM(s.sales),0)*100,2),ROUND(SUM(s.sales)/NULLIF(SUM(s.orders),0),0),NULL,NULL,1,NULL 
FROM yearly_sales as s
JOIN yearly_target as t ON s.yearly = t.yearly)

SELECT year, target,sales,CONCAT(FORMAT(achievement_pct,2),"%") as achievement_pct,varience,orders,customers,CONCAT(FORMAT(profit_margin,2),"%") as profit_margin,
avg_sales_per_order,running_yearly_sales,
CONCAT(FORMAT(yoy_growth,2),"%") as yoy_growth
FROM report
ORDER BY total,year_sorting;