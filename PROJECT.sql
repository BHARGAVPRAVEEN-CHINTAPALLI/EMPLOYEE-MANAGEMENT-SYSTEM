CREATE DATABASE PROJECT_DB;

USE PROJECT_DB;

-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);

SELECT * FROM JOBDEPARTMENT;

-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

SELECT * FROM SALARYBONUS;

-- Table 3: Employee
CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

SELECT * FROM EMPLOYEE;

-- Table 4: Qualification
CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

SELECT * FROM QUALIFICATION;

-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

SELECT * FROM LEAVES;

-- Table 6: Payroll
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);

SELECT * FROM PAYROLL;

-- 1. EMPLOYEE INSIGHTS

-- How many unique employees are currently in the system?
SELECT COUNT(DISTINCT EMP_ID) AS UNIQUE_EMPLOYEES FROM EMPLOYEE;

-- Which departments have the highest number of employees?
SELECT JD.JOBDEPT,COUNT(E.EMP_ID) AS EMPLOYEE_COUNT
FROM EMPLOYEE E
INNER JOIN JOBDEPARTMENT JD ON
JD.JOB_ID = E.JOB_ID
GROUP BY JOBDEPT
ORDER BY EMPLOYEE_COUNT DESC;

-- What is the average salary per department?

ALTER TABLE JOBDEPARTMENT
ADD COLUMN MIN_SALARY INT,
ADD COLUMN MAX_SALARY INT;

UPDATE JOBDEPARTMENT
SET 
    MIN_SALARY = CAST(REPLACE(TRIM(SUBSTRING_INDEX(SALARYRANGE, '-', 1)), '$', '') AS UNSIGNED),
    MAX_SALARY = CAST(REPLACE(TRIM(SUBSTRING_INDEX(SALARYRANGE, '-', -1)), '$', '') AS UNSIGNED);

SELECT JOBDEPT , AVG((MIN_SALARY + MAX_SALARY)/2) AS AVG_SALARY
FROM JOBDEPARTMENT 
GROUP BY JOBDEPT
ORDER BY AVG_SALARY DESC; 

-- Who are the top 5 highest-paid employees?
SELECT E.FIRSTNAME,E.LASTNAME,P.TOTAL_AMOUNT 
FROM EMPLOYEE E
INNER JOIN PAYROLL P 
ON E.EMP_ID = P.EMP_ID
ORDER BY P.TOTAL_AMOUNT DESC LIMIT 5;

-- What is the total salary expenditure across the company?
SELECT SUM(TOTAL_AMOUNT) AS TOTAL_SALARY_EXPENDITURE
FROM PAYROLL;

-- 2. JOB ROLE AND DEPARTMENT ANALYSIS

-- How many different job roles exist in each department?
SELECT JOBDEPT AS JOB_ROLES, COUNT(DISTINCT NAME) AS COUNTS FROM JOBDEPARTMENT
GROUP BY JOBDEPT
ORDER BY COUNTS DESC;

-- What is the average salary range per department?
SELECT JOBDEPT , AVG((MIN_SALARY + MAX_SALARY)/2) AS AVG_SALARY
FROM JOBDEPARTMENT
GROUP BY JOBDEPT;

-- Which job roles offer the highest salary?
SELECT JD.NAME, (JD.MIN_SALARY + JD.MAX_SALARY)/2 AS AVG_ROLE_SALARY
FROM JOBDEPARTMENT JD
ORDER BY AVG_ROLE_SALARY DESC
LIMIT 5;

-- Which departments have the highest total salary allocation?
SELECT JD.JOBDEPT,SUM(P.TOTAL_AMOUNT) AS TOTAL_SALARY_ALLOCATION
FROM JOBDEPARTMENT JD
INNER JOIN PAYROLL P ON
JD.JOB_ID = P.JOB_ID
GROUP BY JD.JOBDEPT
ORDER BY TOTAL_SALARY_ALLOCATION DESC;

-- 3. QUALIFICATION AND SKILLS ANALYSIS

-- How many employees have at least one qualification listed?
SELECT COUNT(DISTINCT E.EMP_ID) AS EMPLOYEES_WITH_QUALIFICATION
FROM EMPLOYEE E
INNER JOIN QUALIFICATION Q
ON E.EMP_ID = Q.EMP_ID;

-- Which positions require the most qualifications?
SELECT POSITION, COUNT(DISTINCT REQUIREMENTS) AS QUALIFICATION_COUNT
FROM QUALIFICATION 
GROUP BY POSITION
ORDER BY QUALIFICATION_COUNT DESC;


-- Which employees have the highest number of qualifications?
SELECT Q.EMP_ID, COUNT(Q.QUALID) AS COUNTS
FROM QUALIFICATION Q
GROUP BY Q.EMP_ID
ORDER BY COUNTS DESC;

-- 4. LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
SELECT YEAR(L.DATE) AS LEAVE_YEAR, COUNT(DISTINCT l.EMP_ID) AS EMPLOYEES_ON_LEAVE
FROM LEAVES L
GROUP BY LEAVE_YEAR
ORDER BY EMPLOYEES_ON_LEAVE DESC;

-- What is the average number of leave days taken by its employees per department?
SELECT jd.jobdept, AVG(emp_leave.leave_count) AS avg_leave_days
FROM (
    SELECT e.emp_ID, COUNT(l.Date) AS leave_count
    FROM employee e
    JOIN LEAVES l ON e.emp_ID = l.emp_ID
    GROUP BY e.emp_ID
) AS emp_leave
JOIN employee e ON emp_leave.emp_ID = e.emp_ID
JOIN jobdepartment jd ON e.Job_ID = jd.Job_ID
GROUP BY jd.jobdept
ORDER BY avg_leave_days DESC;

-- Which employees have taken the most leaves?
SELECT E.FIRSTNAME,E.LASTNAME, COUNT(L.EMP_ID) AS LEAVES_TAKEN FROM EMPLOYEE E
INNER JOIN LEAVES L
ON E.EMP_ID = L.EMP_ID
GROUP BY E.EMP_ID
ORDER BY LEAVES_TAKEN DESC;

-- What is the total number of leave days taken company-wide?
SELECT COUNT(*) AS TOTAL_COMPANY_LEAVES
FROM LEAVES;

-- How do leave days correlate with payroll amounts?


-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- What is the total monthly payroll processed?
SELECT YEAR(P.DATE) AS YEAR,
       MONTH(P.DATE) AS MONTH,
       SUM(P.TOTAL_AMOUNT) AS MONTHLY_PAYROLL
FROM PAYROLL P
GROUP BY YEAR(P.DATE) , MONTH(P.DATE)
ORDER BY YEAR,MONTH;

-- What is the average bonus given per department?
SELECT JD.JOBDEPT AS DEPARTMENT,AVG(S.BONUS) AS AVG_BONUS
FROM SALARYBONUS S
INNER JOIN JOBDEPARTMENT JD ON
JD.JOB_ID = S.JOB_ID
GROUP BY JD.JOBDEPT
ORDER BY AVG_BONUS DESC;

-- Which department receives the highest total bonuses?
SELECT JD.JOBDEPT AS DEPARTMENT,SUM(S.BONUS) AS HIGHEST_BONUS
FROM SALARYBONUS S
INNER JOIN JOBDEPARTMENT JD ON
JD.JOB_ID = S.JOB_ID
GROUP BY JD.JOBDEPT
ORDER BY HIGHEST_BONUS DESC LIMIT 1;

-- What is the average value of total_amount after considering leave deductions?



