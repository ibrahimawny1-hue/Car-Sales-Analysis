-- 1) عرض كل الداتا
SELECT *
FROM Car_Sales_Data csd;

-- 2) أول 10 صفوف
SELECT *
FROM Car_Sales_Data csd
LIMIT 10;

-- 3) العربيات اللي سعرها أكبر من 50,000
SELECT csd.Company, csd.Model, csd.[Price ($)]
FROM Car_Sales_Data csd
WHERE csd.[Price ($)] > 50000
ORDER BY csd.[Price ($)] DESC;

-- 4) إجمالي المبيعات ومتوسط السعر
SELECT csd.Model ,COUNT(*) AS cars_sold,
       SUM(csd.[Price ($)]) AS total_revenue,
       ROUND(AVG(csd.[Price ($)]), 2) AS avg_price
FROM Car_Sales_Data csd;

-- 5) مبيعات كل شركة
SELECT csd.Company,
       COUNT(*) AS cars_sold,
       SUM(csd.[Price ($)]) AS revenue
FROM Car_Sales_Data csd
GROUP BY csd.Company
ORDER BY revenue DESC;

-- 6) المناطق اللي إيرادها أكبر من 100 مليون
SELECT csd.Dealer_Region,
       SUM(csd.[Price ($)]) AS revenue
FROM Car_Sales_Data csd
GROUP BY csd.Dealer_Region
HAVING SUM(csd.[Price ($)]) > 100000000;

-- 7) المبيعات حسب السنة
SELECT substr(csd.[Date], -4) AS year,
       COUNT(*) AS cars_sold,
       SUM(csd.[Price ($)]) AS revenue
FROM Car_Sales_Data csd
GROUP BY year;

-- 8) أهم مؤشرات الأداء (KPIs)
SELECT csd.Company , csd.Model ,csd.Dealer_Name ,COUNT(*) AS cars_sold,
       SUM(csd.[Price ($)]) AS total_revenue,
       ROUND(AVG(csd.[Price ($)]), 2) AS avg_price,
       MIN(csd.[Price ($)]) AS min_price,
       MAX(csd.[Price ($)]) AS max_price,
       COUNT(DISTINCT csd.Dealer_Name) AS dealers,
       COUNT(DISTINCT csd.Company) AS companies,
       COUNT(DISTINCT csd.Model) AS models
FROM Car_Sales_Data csd;

-- 9) المبيعات حسب الشهر (لكل سنة)
SELECT substr(csd.[Date], -4) AS year,
       CAST(substr(csd.[Date], 1, instr(csd.[Date], '/') - 1) AS INTEGER) AS month,
       COUNT(*) AS cars_sold,
       SUM(csd.[Price ($)]) AS revenue
FROM Car_Sales_Data csd
GROUP BY year, month
ORDER BY year, month;

-- 10) المبيعات حسب الموديل
SELECT csd.Company,
       csd.Model,
       COUNT(*) AS cars_sold,
       SUM(csd.[Price ($)]) AS revenue,
       ROUND(AVG(csd.[Price ($)]), 2) AS avg_price
FROM Car_Sales_Data csd
GROUP BY csd.Company, csd.Model
ORDER BY revenue DESC;

-- 11) أعلى 5 وكلاء في الإيراد
SELECT csd.Dealer_Name, SUM(csd.[Price ($)]) AS revenue
FROM Car_Sales_Data csd
GROUP BY csd.Dealer_Name
ORDER BY revenue DESC
LIMIT 5;

-- 12) المبيعات حسب الجنس
SELECT csd.Gender, COUNT(*) AS cars_sold, SUM(csd.[Price ($)]) AS revenue
FROM Car_Sales_Data csd
GROUP BY csd.Gender;

-- 13) نسبة كل نوع هيكل من المبيعات
SELECT csd.[Body Style],
       COUNT(*) AS cars_sold,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM Car_Sales_Data), 2) AS pct
FROM Car_Sales_Data csd
GROUP BY csd.[Body Style]
ORDER BY cars_sold DESC;

-- 14) مستويات الأسعار بـ CASE
SELECT CASE
           WHEN csd.[Price ($)] < 20000 THEN ' Low'
           WHEN csd.[Price ($)] < 35000 THEN ' Medium'
           ELSE ' High'
       END AS price_level,
       COUNT(*) AS cars_sold,
       SUM(csd.[Price ($)]) AS revenue
FROM Car_Sales_Data csd
GROUP BY price_level
ORDER BY price_level;

-- 15) مستويات دخل العملاء بـ CASE
SELECT CASE
           WHEN csd.[Annual Income] = 13500 THEN ' 13500 (check)'
           WHEN csd.[Annual Income] < 500000 THEN 'Low'
           WHEN csd.[Annual Income] < 1000000 THEN ' Medium'
           ELSE ' High'
       END AS income_level,
       COUNT(*) AS customers,
       ROUND(AVG(csd.[Price ($)]), 2) AS avg_price
FROM Car_Sales_Data csd
GROUP BY income_level
ORDER BY income_level;

-- 16) VIEW لمبيعات الشركات ومستوى كل شركة

CREATE VIEW vw_company_sales AS
SELECT csd.Company,
       COUNT(*) AS cars_sold,
       SUM(csd.[Price ($)]) AS revenue,
       CASE
           WHEN SUM(csd.[Price ($)]) >= 30000000 THEN 'High'
           WHEN SUM(csd.[Price ($)]) >= 15000000 THEN 'Medium'
           ELSE 'Low'
       END AS company_level
FROM Car_Sales_Data csd
GROUP BY csd.Company;

SELECT * FROM vw_company_sales ORDER BY revenue DESC;

-- 17) VIEW للمبيعات الشهرية
DROP VIEW IF EXISTS vw_monthly_sales;
CREATE VIEW vw_monthly_sales AS
SELECT substr(csd.[Date], -4) AS year,
       CAST(substr(csd.[Date], 1, instr(csd.[Date], '/') - 1) AS INTEGER) AS month,
       COUNT(*) AS cars_sold,
       SUM(csd.[Price ($)]) AS revenue
FROM Car_Sales_Data csd
GROUP BY year, month;

SELECT * FROM vw_monthly_sales ORDER BY year, month;

