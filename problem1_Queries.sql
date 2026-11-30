-- Q1: answers for Lab 5, Problem 1. Run through run_problem1.py (it writes problem1_Answers.txt)
USE company;

-- ===== A. Nested queries =====
-- Q1.1a
SELECT fname, lname, salary FROM employee
WHERE salary > (SELECT AVG(salary) FROM employee);

-- Q1.1b
SELECT fname, lname, salary FROM employee
WHERE salary = (SELECT MAX(salary) FROM employee);

-- Q1.2a
SELECT e.fname, e.lname FROM employee e
WHERE EXISTS (SELECT * FROM works_on w WHERE w.essn = e.ssn);

-- Q1.2b
SELECT e.fname, e.lname FROM employee e
WHERE NOT EXISTS (SELECT * FROM works_on w WHERE w.essn = e.ssn);

-- Q1.2c
SELECT e.fname, e.lname FROM employee e
WHERE EXISTS (SELECT * FROM dependent d WHERE d.essn = e.ssn);

-- Q1.2d
SELECT e.fname, e.lname FROM employee e
WHERE NOT EXISTS (SELECT * FROM dependent d WHERE d.essn = e.ssn);

-- Q1.2e
SELECT e.fname, e.lname FROM employee e
WHERE NOT EXISTS (SELECT * FROM employee s WHERE s.super_ssn = e.ssn);

-- Q1.2f
SELECT d.Dnumber, d.Dname FROM department d
WHERE NOT EXISTS (SELECT * FROM project p WHERE p.Dno = d.Dnumber);

-- Q1.3a  (department 4 = Administration)
SELECT fname, lname, salary FROM employee
WHERE salary > ALL (SELECT salary FROM employee WHERE Dno = 4);

-- Q1.3b
SELECT fname, lname, salary FROM employee
WHERE salary > ANY (SELECT salary FROM employee WHERE Dno = 4);

-- Q1.3c
SELECT fname, lname, salary FROM employee
WHERE salary > (SELECT MAX(salary) FROM employee WHERE Dno = 4);

-- Q1.4a
-- Correlated: the inner query uses e.Dno from the outer query, so it runs again for every outer row;
-- a non-correlated subquery does not use the outer query, so MySQL runs it once.
SELECT e.fname, e.lname, e.salary FROM employee e
WHERE e.salary > (SELECT AVG(x.salary) FROM employee x WHERE x.Dno = e.Dno);

-- Q1.4b
SELECT e.fname, e.lname, e.salary,
       (SELECT AVG(x.salary) FROM employee x WHERE x.Dno = e.Dno) AS dept_avg_salary
FROM employee e;

-- Q1.5a
SELECT MAX(t.avg_sal) AS highest_avg_salary
FROM (SELECT Dno, AVG(salary) AS avg_sal FROM employee GROUP BY Dno) t;

-- Q1.5b
SELECT Dno, AVG(salary) AS avg_sal FROM employee
GROUP BY Dno
HAVING AVG(salary) > (SELECT AVG(salary) FROM employee);

-- Q1.6  (division, department 5 has 3 projects)
SELECT e.fname, e.lname FROM employee e
WHERE NOT EXISTS (
    SELECT * FROM project p
    WHERE p.Dno = 5
      AND NOT EXISTS (SELECT * FROM works_on w WHERE w.essn = e.ssn AND w.Pno = p.Pnumber));

-- ===== B. Combine the results of queries =====
-- Q1.7a
SELECT lname AS name FROM employee
UNION
SELECT dependent_name FROM dependent;

-- Q1.7b
-- UNION removes repeated rows (Zelaya and Alice appear once); UNION ALL keeps every row, so they appear twice or more.
SELECT lname AS name FROM employee
UNION ALL
SELECT dependent_name FROM dependent;

-- Q1.7c
SELECT lname AS name, 'Employee' AS person_type FROM employee
UNION
SELECT dependent_name, 'Dependent' FROM dependent;

-- Q1.8a
SELECT Dno FROM employee
INTERSECT
SELECT Dno FROM project;

-- Q1.8b
SELECT Dno FROM employee
EXCEPT
SELECT Dno FROM project;

-- Q1.8c
SELECT DISTINCT e.Dno FROM employee e
WHERE NOT EXISTS (SELECT * FROM project p WHERE p.Dno = e.Dno);

-- ===== C. Reports =====
-- Q1.9a
SELECT fname, lname, salary,
       CASE WHEN salary < 3000 THEN 'Low'
            WHEN salary <= 6000 THEN 'Medium'
            ELSE 'High' END AS salary_level
FROM employee;

-- Q1.9b
SELECT CASE WHEN salary < 3000 THEN 'Low'
            WHEN salary <= 6000 THEN 'Medium'
            ELSE 'High' END AS salary_level,
       COUNT(*) AS employees
FROM employee
GROUP BY salary_level;

-- Q1.10a
CREATE VIEW dept_summary AS
SELECT d.Dname, COUNT(e.ssn) AS num_employees, COALESCE(SUM(e.salary), 0) AS total_salary
FROM department d LEFT JOIN employee e ON e.Dno = d.Dnumber
GROUP BY d.Dnumber, d.Dname;

-- Q1.10b
SELECT * FROM dept_summary WHERE num_employees > 1;

-- Q1.10c
-- total_salary of Research changes (+500) because a view stores the query, not the data: it is re-run on the current rows.
SELECT * FROM dept_summary WHERE Dname = 'Research';
UPDATE employee SET salary = salary + 500 WHERE ssn = '123456789';
SELECT * FROM dept_summary WHERE Dname = 'Research';

-- Q1.10d
DROP VIEW dept_summary;

-- Q1.11
SELECT p.Pname, d.Dname,
       COUNT(w.essn) AS num_employees,
       COALESCE(SUM(w.hours), 0) AS total_hours
FROM project p
JOIN department d ON d.Dnumber = p.Dno
LEFT JOIN works_on w ON w.Pno = p.Pnumber
GROUP BY p.Pnumber, p.Pname, d.Dname
ORDER BY total_hours DESC;
