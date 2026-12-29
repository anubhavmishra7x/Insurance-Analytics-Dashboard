CREATE DATABASE PolicyDB;
USE PolicyDB;
show tables;
USE PolicyDB;
SELECT COUNT(DISTINCT `Customer ID`) AS Total_Customers 
FROM Customer_Information;
SELECT COUNT(`Policy ID`) AS Total_Policies 
FROM Policy_Details;
SELECT SUM(`Claim Amount`) AS Total_Claim_Amount 
FROM Claims;
SELECT AVG(`Coverage Amount`) AS Avg_Coverage_Amount 
FROM Policy_Details;
SELECT AVG(`Premium Amount`) AS Avg_Premium_Amount 
FROM Policy_Details;
SELECT 
  (SUM(CASE WHEN `Status` = 'Active' THEN 1 ELSE 0 END) / COUNT(*)) * 100 AS Active_Percentage 
FROM Policy_Details;
SELECT `Status`, COUNT(*) AS Policy_Count 
FROM Policy_Details 
GROUP BY `Status`;
SELECT `Status`, COUNT(*) AS Policy_Count 
FROM Policy_Details 
GROUP BY `Status` 
ORDER BY Policy_Count DESC 
LIMIT 1;
SELECT 
  SUM(CASE WHEN `Status` = 'Active' THEN 1 ELSE 0 END) * 1.0 / 
  SUM(CASE WHEN `Status` != 'Active' THEN 1 ELSE 0 END) AS Active_To_Inactive_Ratio 
FROM Policy_Details;
SELECT 
  CASE 
    WHEN c.`Age` < 25 THEN '<25'
    WHEN c.`Age` BETWEEN 25 AND 35 THEN '25-35'
    WHEN c.`Age` BETWEEN 36 AND 50 THEN '36-50'
    WHEN c.`Age` BETWEEN 51 AND 65 THEN '51-65'
    ELSE '65+' 
  END AS Age_Group, 
  COUNT(p.`Policy ID`) AS Policy_Count
FROM Customer_Information c
JOIN Policy_Details p ON c.`Customer ID` = p.`Customer ID`
GROUP BY Age_Group
ORDER BY Policy_Count DESC
LIMIT 1;
SELECT 
  CASE 
    WHEN c.`Age` < 25 THEN '<25'
    WHEN c.`Age` BETWEEN 25 AND 35 THEN '25-35'
    WHEN c.`Age` BETWEEN 36 AND 50 THEN '36-50'
    WHEN c.`Age` BETWEEN 51 AND 65 THEN '51-65'
    ELSE '65+' 
  END AS Age_Group, 
  COUNT(p.`Policy ID`) AS Policy_Count
FROM Customer_Information c
JOIN Policy_Details p ON c.`Customer ID` = p.`Customer ID`
GROUP BY Age_Group
ORDER BY Policy_Count DESC
LIMIT 3;
SELECT c.`Gender`, COUNT(p.`Policy ID`) AS Policy_Count
FROM Customer_Information c
JOIN Policy_Details p ON c.`Customer ID` = p.`Customer ID`
GROUP BY c.`Gender`
ORDER BY Policy_Count DESC
LIMIT 1;
SELECT ABS(
  SUM(CASE WHEN c.`Gender` = 'Male' THEN 1 ELSE 0 END) - 
  SUM(CASE WHEN c.`Gender` = 'Female' THEN 1 ELSE 0 END)
) AS Gender_Difference
FROM Customer_Information c
JOIN Policy_Details p ON c.`Customer ID` = p.`Customer ID`;
SELECT `Policy Type`, COUNT(*) AS Policy_Count 
FROM Policy_Details 
GROUP BY `Policy Type` 
ORDER BY Policy_Count DESC 
LIMIT 1;
SELECT `Policy Type`, COUNT(*) AS Policy_Count 
FROM Policy_Details 
GROUP BY `Policy Type` 
ORDER BY Policy_Count ASC 
LIMIT 1;
SELECT `Policy Type`, COUNT(*) AS Policy_Count 
FROM Policy_Details 
WHERE `Policy Type` IN ('Auto', 'Health') 
GROUP BY `Policy Type`;
SELECT SUM(Policy_Count) FROM (
    SELECT `Policy Type`, COUNT(*) AS Policy_Count 
    FROM Policy_Details 
    GROUP BY `Policy Type`
) t;
WITH Yearly_Premium AS (
    SELECT YEAR(`Policy Start Date`) AS Start_Year, AVG(`Premium Amount`) AS Avg_Premium
    FROM Policy_Details
    GROUP BY Start_Year
),
Growth_Calculated AS (
    SELECT Start_Year, Avg_Premium,
           (Avg_Premium - LAG(Avg_Premium) OVER (ORDER BY Start_Year)) / LAG(Avg_Premium) OVER (ORDER BY Start_Year) * 100 AS Growth_Rate
    FROM Yearly_Premium
)
SELECT AVG(Growth_Rate) AS Avg_Premium_Growth_Rate 
FROM Growth_Calculated;
WITH Yearly_Premium AS (
    SELECT YEAR(`Policy Start Date`) AS Start_Year, AVG(`Premium Amount`) AS Avg_Premium
    FROM Policy_Details
    GROUP BY Start_Year
)
SELECT Start_Year, Avg_Premium,
       (Avg_Premium - LAG(Avg_Premium) OVER (ORDER BY Start_Year)) / LAG(Avg_Premium) OVER (ORDER BY Start_Year) * 100 AS Growth_Rate
FROM Yearly_Premium;
WITH Yearly_Premium AS (
    SELECT YEAR(`Policy Start Date`) AS Start_Year, AVG(`Premium Amount`) AS Avg_Premium
    FROM Policy_Details
    GROUP BY Start_Year
),
Growth_Calculated AS (
    SELECT (Avg_Premium - LAG(Avg_Premium) OVER (ORDER BY Start_Year)) / LAG(Avg_Premium) OVER (ORDER BY Start_Year) * 100 AS Growth_Rate
    FROM Yearly_Premium
)
SELECT MAX(Growth_Rate) - MIN(Growth_Rate) AS Growth_Range_Difference 
FROM Growth_Calculated;
SELECT YEAR(`Policy End Date`) AS End_Year, COUNT(*) AS Policies_Ending_Count
FROM Policy_Details
WHERE YEAR(`Policy End Date`) BETWEEN 2016 AND 2034
GROUP BY End_Year
ORDER BY End_Year;