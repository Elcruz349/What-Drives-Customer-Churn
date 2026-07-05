-- ============================================================
-- BANK CUSTOMER CHURN ANALYSIS
-- Data Cleaning Script
-- Tool: SQL Server (SSMS)
-- Author: Michael Inyang Inwang
-- ============================================================


-- ============================================================
-- STEP 1: CREATE BACKUP TABLE
-- ============================================================

SELECT * INTO [dbo].[Bank_Churn_Dirty]
FROM [dbo].[bank_churn_new];


-- ============================================================
-- STEP 2: EXPLORE THE DATA
-- ============================================================

-- View first 10 rows
SELECT TOP 10 * FROM [dbo].[bank_churn_new];

-- Count total rows
SELECT COUNT(*) AS Total_Rows FROM [dbo].[bank_churn_new];

-- Check all column names
SELECT COLUMN_NAME 
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'bank_churn_new';

-- Check age range
SELECT MIN([age]) AS Min_Age, MAX([age]) AS Max_Age
FROM [dbo].[bank_churn_new];

-- Check credit score range
SELECT MIN([credit_score]) AS Min_Score, MAX([credit_score]) AS Max_Score
FROM [dbo].[bank_churn_new];

-- Check balance range
SELECT MIN([balance]) AS Min_Balance, MAX([balance]) AS Max_Balance
FROM [dbo].[bank_churn_new];

-- Check salary range
SELECT MIN([estimated_salary]) AS Min_Salary, MAX([estimated_salary]) AS Max_Salary
FROM [dbo].[bank_churn_new];

-- Check credit limit range
SELECT MIN([limite_credito]) AS Min_Limit, MAX([limite_credito]) AS Max_Limit
FROM [dbo].[bank_churn_new];

-- Check gender distribution
SELECT [gender], COUNT(*) AS Total
FROM [dbo].[bank_churn_new]
GROUP BY [gender];

-- Check country distribution
SELECT [country], COUNT(*) AS Total
FROM [dbo].[bank_churn_new]
GROUP BY [country];

-- Check churn distribution
SELECT [churn], COUNT(*) AS Total
FROM [dbo].[bank_churn_new]
GROUP BY [churn];

-- Check active member distribution
SELECT [active_member], COUNT(*) AS Total
FROM [dbo].[bank_churn_new]
GROUP BY [active_member];

-- Check products number distribution
SELECT [products_number], COUNT(*) AS Total
FROM [dbo].[bank_churn_new]
GROUP BY [products_number]
ORDER BY [products_number];


-- ============================================================
-- STEP 3: CHECK AND REMOVE DUPLICATES
-- ============================================================

-- Check for duplicates by account number
SELECT [numero_conta], COUNT(*) AS CNT
FROM [dbo].[bank_churn_new]
GROUP BY [numero_conta]
HAVING COUNT(*) > 1;

-- Add row_id to safely identify and delete duplicates
ALTER TABLE [dbo].[bank_churn_new]
ADD [row_id] INT IDENTITY(1,1);

-- Delete duplicates keeping only the first occurrence
DELETE FROM [dbo].[bank_churn_new]
WHERE [row_id] IN (
    SELECT [row_id] FROM (
        SELECT [row_id],
        ROW_NUMBER() OVER (
            PARTITION BY [numero_conta]
            ORDER BY [row_id]
        ) AS rownum
        FROM [dbo].[bank_churn_new]
    ) AS Sub
    WHERE rownum > 1
);

-- Verify duplicates are gone
SELECT [numero_conta], COUNT(*) AS CNT
FROM [dbo].[bank_churn_new]
GROUP BY [numero_conta]
HAVING COUNT(*) > 1;

-- Drop row_id column after use
ALTER TABLE [dbo].[bank_churn_new]
DROP COLUMN [row_id];


-- ============================================================
-- STEP 4: FIX INVALID AGES
-- ============================================================

-- Check invalid ages (below 18)
SELECT [age], COUNT(*) AS CNT
FROM [dbo].[bank_churn_new]
WHERE [age] < 18
GROUP BY [age]
ORDER BY [age];

-- Allow NULL in age column first
ALTER TABLE [dbo].[bank_churn_new]
ALTER COLUMN [age] SMALLINT NULL;

-- Set invalid ages to NULL
UPDATE [dbo].[bank_churn_new]
SET [age] = NULL
WHERE [age] < 18;

-- Verify
SELECT MIN([age]) AS Min_Age, MAX([age]) AS Max_Age
FROM [dbo].[bank_churn_new];


-- ============================================================
-- STEP 5: FIX INVALID CREDIT SCORES
-- ============================================================

-- Check for invalid credit scores
SELECT [credit_score], COUNT(*) AS CNT
FROM [dbo].[bank_churn_new]
WHERE [credit_score] = 999
GROUP BY [credit_score];

-- Allow NULL in credit_score column
ALTER TABLE [dbo].[bank_churn_new]
ALTER COLUMN [credit_score] SMALLINT NULL;

-- Replace 999 with NULL
UPDATE [dbo].[bank_churn_new]
SET [credit_score] = NULL
WHERE [credit_score] = 999;

-- Verify
SELECT MIN([credit_score]) AS Min_Score, MAX([credit_score]) AS Max_Score
FROM [dbo].[bank_churn_new];


-- ============================================================
-- STEP 6: FIX NEGATIVE BALANCE VALUES
-- ============================================================

-- Check negative balances
SELECT [balance], COUNT(*) AS CNT
FROM [dbo].[bank_churn_new]
WHERE [balance] < 0
GROUP BY [balance]
ORDER BY [balance];

-- Remove negative sign using ABS()
UPDATE [dbo].[bank_churn_new]
SET [balance] = ABS([balance])
WHERE [balance] < 0;

-- Verify
SELECT MIN([balance]) AS Min_Balance
FROM [dbo].[bank_churn_new];


-- ============================================================
-- STEP 7: STANDARDISE TEXT COLUMNS
-- ============================================================

-- Capitalise first letter of customer name
UPDATE [dbo].[bank_churn_new]
SET [nome] = UPPER(LEFT([nome], 1)) + LOWER(SUBSTRING([nome], 2, LEN([nome])))
WHERE [nome] IS NOT NULL;

-- Check gender values
SELECT DISTINCT [gender] FROM [dbo].[bank_churn_new];

-- Check country values
SELECT DISTINCT [country] FROM [dbo].[bank_churn_new];


-- ============================================================
-- STEP 8: CREATE LABEL COLUMNS
-- ============================================================

-- 8a: Age Group Label
ALTER TABLE [dbo].[bank_churn_new]
ADD [age_group] VARCHAR(50);

UPDATE [dbo].[bank_churn_new]
SET [age_group] = 
    CASE
        WHEN [age] BETWEEN 18 AND 25 THEN '18-25'
        WHEN [age] BETWEEN 26 AND 35 THEN '26-35'
        WHEN [age] BETWEEN 36 AND 45 THEN '36-45'
        WHEN [age] BETWEEN 46 AND 55 THEN '46-55'
        WHEN [age] BETWEEN 56 AND 65 THEN '56-65'
        WHEN [age] BETWEEN 66 AND 92 THEN '66-92'
        ELSE 'Unknown'
    END;

-- 8b: Credit Score Label
ALTER TABLE [dbo].[bank_churn_new]
ADD [credit_score_label] VARCHAR(50);

UPDATE [dbo].[bank_churn_new]
SET [credit_score_label] = 
    CASE
        WHEN [credit_score] >= 800 THEN 'Excellent'
        WHEN [credit_score] >= 740 THEN 'Very Good'
        WHEN [credit_score] >= 670 THEN 'Good'
        WHEN [credit_score] >= 580 THEN 'Fair'
        WHEN [credit_score] >= 350 THEN 'Poor'
        ELSE 'Unknown'
    END;

-- 8c: Salary Group Label
ALTER TABLE [dbo].[bank_churn_new]
ADD [salary_group] VARCHAR(50);

UPDATE [dbo].[bank_churn_new]
SET [salary_group] = 
    CASE
        WHEN [estimated_salary] < 25000 THEN 'Very Low (0-25K)'
        WHEN [estimated_salary] < 50000 THEN 'Low (25K-50K)'
        WHEN [estimated_salary] < 100000 THEN 'Medium (50K-100K)'
        WHEN [estimated_salary] < 150000 THEN 'High (100K-150K)'
        WHEN [estimated_salary] <= 200000 THEN 'Very High (150K-200K)'
        ELSE 'Unknown'
    END;

-- 8d: Credit Limit Label
ALTER TABLE [dbo].[bank_churn_new]
ADD [limite_credito_label] VARCHAR(50);

UPDATE [dbo].[bank_churn_new]
SET [limite_credito_label] = 
    CASE
        WHEN [limite_credito] = 0 THEN 'No Credit Limit'
        WHEN [limite_credito] < 50000 THEN 'Very Low (0-50K)'
        WHEN [limite_credito] < 150000 THEN 'Low (50K-150K)'
        WHEN [limite_credito] < 300000 THEN 'Medium (150K-300K)'
        WHEN [limite_credito] < 450000 THEN 'High (300K-450K)'
        WHEN [limite_credito] <= 609778 THEN 'Very High (450K-610K)'
        ELSE 'Unknown'
    END;

-- 8e: Active Member Label
ALTER TABLE [dbo].[bank_churn_new]
ADD [active_member_label] VARCHAR(50);

UPDATE [dbo].[bank_churn_new]
SET [active_member_label] = 
    CASE
        WHEN [active_member] = 1 THEN 'Active'
        WHEN [active_member] = 0 THEN 'Inactive'
        ELSE 'Unknown'
    END;

-- 8f: Churn Label
ALTER TABLE [dbo].[bank_churn_new]
ADD [churn_label] VARCHAR(50);

UPDATE [dbo].[bank_churn_new]
SET [churn_label] = 
    CASE
        WHEN [churn] = 1 THEN 'Yes'
        WHEN [churn] = 0 THEN 'No'
        ELSE 'Unknown'
    END;


-- ============================================================
-- STEP 9: FINAL VERIFICATION
-- ============================================================

-- Check total rows after cleaning
SELECT COUNT(*) AS Total_Rows FROM [dbo].[bank_churn_new];

-- Check for any remaining nulls in key columns
SELECT
    SUM(CASE WHEN [age] IS NULL THEN 1 ELSE 0 END) AS Null_Age,
    SUM(CASE WHEN [credit_score] IS NULL THEN 1 ELSE 0 END) AS Null_Credit_Score,
    SUM(CASE WHEN [balance] IS NULL THEN 1 ELSE 0 END) AS Null_Balance,
    SUM(CASE WHEN [gender] IS NULL THEN 1 ELSE 0 END) AS Null_Gender,
    SUM(CASE WHEN [country] IS NULL THEN 1 ELSE 0 END) AS Null_Country
FROM [dbo].[bank_churn_new];

-- Final preview of cleaned data
SELECT TOP 10 * FROM [dbo].[bank_churn_new];

-- ============================================================
-- END OF CLEANING SCRIPT
-- ============================================================
