-- =====================================================================
-- Project: CDACL-005 (Purchase Pattern Analytics)
-- Student: Reem Koubeh
-- Description: SQL scripts for Data Exploration, Profiling, and Root Cause Analysis.
-- =====================================================================

-- =====================================================================
-- SECTION 1: DATA EXPLORATION (Initial Setup)
-- =====================================================================

-- 1.1. List available databases
show databases;

-- 1.2. Show tables in the target database
show tables from project_purchase_pattern_analysis;

-- 1.3. Describe table schema (Columns and Data Types)
describe project_purchase_pattern_analysis.mytable;

-- 1.4. Preview raw data (Sample of 10 rows)
select * from project_purchase_pattern_analysis.mytable limit 10;


-- =====================================================================
-- SECTION 2: DATA PROFILING & QUALITY CHECKS
-- =====================================================================

-- 2.1. General Data Profiling (Counts of anomalies)
select count(*) as Total_Rows,
sum(case when Quantity < 0 then 1 else 0 end) as Negative_Quantity_Rows,
sum(case when Quantity = 0 then 1 else 0 end) as Zero_Quantity_Rows,
sum(case when Price < 0 then 1 else 0 end) as Negative_Price_Rows,
sum(case when Price = 0 then 1 else 0 end) as Zero_Price_Rows,
sum(case when Itemname is null or trim(Itemname) = '' then 1 else 0 end) as Missing_Itemname,
sum(case when CustomerID is null or trim(CustomerID) = '' then 1 else 0 end) as Missing_CustomerID,
sum(case when Country is null or trim(Country) = '' then 1 else 0 end) as Missing_Country
from project_purchase_pattern_analysis.mytable;

-- 2.1b. Breakdown of invalid records (Quantity < 0 OR Price <= 0)
-- Confirms the decomposition of the 2,513 invalid rows cited in the report
select 
count(*) as Total_Invalid_Rows,
sum(case when Price = 0 then 1 else 0 end) as Zero_Price,
sum(case when Price < 0 then 1 else 0 end) as Negative_Price,
sum(case when Quantity < 0 then 1 else 0 end) as Negative_Qty,
sum(case when Quantity < 0 and Price < 0 then 1 else 0 end) as Both_Negative
from project_purchase_pattern_analysis.mytable
where Quantity < 0 or Price <= 0;

-- 2.2. Sample of rows with missing CustomerID
select BillNo, Itemname, Quantity, Price, CustomerID, Country
from project_purchase_pattern_analysis.mytable
where CustomerID is null or trim(CustomerID) = '';

-- 2.3. Investigating rows with negative/zero quantities and prices
select * from project_purchase_pattern_analysis.mytable
where Quantity <= 0 or Price <= 0;

-- 2.4. Count of United Kingdom rows (country concentration)
-- Supports the UK share (93.4% — 487,622 of 522,064) cited in the EDA.
select count(*) as Total_Rows,
sum(case when Country = 'United Kingdom' then 1 else 0 end) as UK_Rows
from project_purchase_pattern_analysis.mytable;

-- =====================================================================
-- SECTION 3: ROOT CAUSE ANALYSIS (Diagnostics & Investigations)
-- =====================================================================

-- 3.1. Identify top 5 highest quantities (Outliers)
select BillNo, Itemname, Quantity, Price
from project_purchase_pattern_analysis.mytable
order by Quantity desc
limit 5;

-- 3.2. Retrieve all details for the specific extreme invoice (BillNo 581483)
select * from project_purchase_pattern_analysis.mytable where BillNo = 581483;

-- 3.2b. Retrieve all details for the second extreme invoice (BillNo 541431)
select * from project_purchase_pattern_analysis.mytable where BillNo = 541431;

-- 3.3. Retrieve full purchasing history of the extreme outlier customer (CustomerID 16446)
select BillNo, Itemname, Quantity, Present_Date 
from project_purchase_pattern_analysis.mytable 
where CustomerID = '16446' 
order by Quantity desc;

-- 3.3b. Retrieve full purchasing history of the second outlier customer (CustomerID 12346)
select BillNo, Itemname, Quantity, Present_Date, Price
from project_purchase_pattern_analysis.mytable 
where CustomerID = '12346' 
order by Quantity desc;

-- 3.4. Investigate root cause: Grouping administrative notes in Itemname
select Itemname as Invalid_Record_Label, 
count(*) as Affected_Transaction_Count
from project_purchase_pattern_analysis.mytable
where Quantity <= 0 or Price <= 0
group by Itemname
order by Affected_Transaction_Count desc;

-- 3.5. Audit Negative Quantities (Checking Price and CustomerID states)
select 
count(*) as Total_Negative_Qty_Records,
sum(case when Price = 0 then 1 else 0 end) as Records_With_Zero_Price,
sum(case when Price > 0 then 1 else 0 end) as Records_With_Positive_Price,
sum(case when Price < 0 then 1 else 0 end) as Records_With_Negative_Price,
min(Price) as Min_Price_Observed,
max(Price) as Max_Price_Observed
from project_purchase_pattern_analysis.mytable
where Quantity < 0;

-- 3.6. Investigate relationship between Negative Quantities and CustomerID
select 
case 
when CustomerID is null or trim(CustomerID) = '' then 'Missing/Empty CustomerID'
else 'Valid CustomerID'
end as Customer_Status,
count(*) as Return_Record_Count
from project_purchase_pattern_analysis.mytable
where Quantity < 0
group by Customer_Status;

-- 3.7. Investigating missing CustomerIDs: Database State vs Mathematical State
select 
case 
when CustomerID is null then 'CustomerID is Null'
when trim(CustomerID) = '' then 'CustomerID is Empty String'
else 'Other'
end as Customer_ID_DB_State,
case 
when Quantity > 0 and Price > 0 then 'Positive Qty & Positive Price'
when Quantity > 0 and Price <= 0 then 'Positive Qty & Non-Positive Price'
when Quantity <= 0 and Price > 0 then 'Non-Positive Qty & Positive Price'
else 'Non-Positive Qty & Non-Positive Price'
end as Transaction_Math_State,
count(*) as Record_Count
from project_purchase_pattern_analysis.mytable
where CustomerID is null or trim(CustomerID) = ''
group by Customer_ID_DB_State, Transaction_Math_State
order by Record_Count desc;

-- 3.7b. CustomerID state of the negatively-priced records (follow-up to 3.7)
-- Result: Missing/Empty = 2 — both negative-price rows from 2.1b are Missing/Empty,
-- i.e. counted inside the 1,139 "Positive Qty & Non-Positive Price" rows of 3.7.
-- Supports the "zero or negative price" wording of Section 5.4 in the report.
select case when CustomerID is null or trim(CustomerID) = '' then 'Missing/Empty' else 'Present' end as Customer_ID_State,
count(*) as Rows_Count
from project_purchase_pattern_analysis.mytable
where Price < 0
group by Customer_ID_State;

-- 3.8. Investigating exact duplicate rows
select BillNo, Itemname, Quantity, Price, Present_Date, count(*) as Duplicate_Count
from project_purchase_pattern_analysis.mytable
group by BillNo, Itemname, Quantity, Price, Present_Date
having count(*) > 1
order by Duplicate_Count desc;

-- 3.9. Checking for missing Itemnames in valid purchases (Zero rows returned)
select count(*) as Missing_Item_Count
from project_purchase_pattern_analysis.mytable 
where (Itemname is null or trim(Itemname) = '') 
and Quantity > 0 
and Price > 0;

-- 3.10. Checking distinct country names for consistency
select distinct Country 
from project_purchase_pattern_analysis.mytable 
order by Country;


-- =====================================================================
-- SECTION 4: DEFERRED QUERIES (Technical Timeout - Moved to Python)
-- =====================================================================

-- 4.1. Checking for same item in same invoice but with different prices
-- Status: FAILED (Timeout). Reason: Grouping 500k+ rows exceeded server's 30s limit.
-- Decision: Executed via Python (Pandas) in the next phase.
/*
select BillNo, Itemname, count(*) as Occurrences, count(distinct Price) as Different_Prices
from project_purchase_pattern_analysis.mytable
where Quantity > 0 and Price > 0
group by BillNo, Itemname
having count(distinct Price) > 1
limit 10;
*/


