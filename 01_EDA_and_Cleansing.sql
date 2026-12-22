-- http://localhost/phpmyadmin >> CREATE DB >> IMPORT CSV FILE >> MAKE FIRST ROW HEADER OF TABLE >> GOTO SQL TAB
-- EXPLORE DATASET ROWS
SELECT * FROM `ibm_hr_employee_attrition` LIMIT 5;
-- EDA: NULL AUDIT
SELECT 
	COUNT(1) AS TOTAL_ROWS,
    COUNT(DISTINCT EmployeeNumber) AS UNIQUE_ROWS,
    SUM(CASE WHEN Attrition IS NULL OR TRIM(Attrition) = 0 THEN 1 ELSE 0 END) AS 'MISSING ATTRITION',
    SUM(CASE WHEN MonthlyIncome IS NULL OR TRIM(MonthlyIncome) <= 0 THEN 1 ELSE 0 END) AS "MISSING MONTLY INCOME"
    FROM `ibm_hr_employee_attrition`;
-- EDA: DETECT ZERO-VARIANCE
SELECT
	COUNT(DISTINCT EmployeeCount) "UNIQUE EMPLOYEES",
    COUNT(DISTINCT StandardHours) "DISTINCT HOURS",
    COUNT(DISTINCT Over18) "UNIQUE OVER18"
FROM `ibm_hr_employee_attrition`;
-- DATA CLEANSING with VIEW & CTE
CREATE OR REPLACE VIEW VW_CLEANSED_HR AS 
	WITH RANKED_ROWS AS(
    	SELECT 
        *, ROW_NUMBER() OVER(PARTITION BY EmployeeNumber
                             ORDER BY TotalWorkingYears DESC) AS RN
        FROM `ibm_hr_employee_attrition`
        WHERE EmployeeNumber IS NOT NULL
    )
SELECT 
	EmployeeNumber,
    TRIM(Department) AS DEPARTMENT,
    TRIM(JobRole) JobRole,
    TRIM(Gender) Gender,
    TRIM(MaritalStatus) AS MaritalStatus,
	CASE WHEN UPPER(TRIM(overtime)) = 'YES' THEN 1 ELSE 0 end AS OVERTIME_FLAG,
	CASE WHEN TRIM(UPPER(Attrition))  = 'YES' THEN 1 ELSE 0 END AS ATTRITION_FLAG,
    TRIM(JobLevel) AS JobLevel
FROM RANKED_ROWS;
SELECT * FROM VW_CLEANSED_HR;
