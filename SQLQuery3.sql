/* =====================
   1. Insert Data from tmp_employees to employees
   ===================== */
INSERT INTO employees (
    employee_id,
    name,
    birth_date,
    nationality,
    hiring_date,
    graduation_grade_percentage,
    address,
    mobile_number
)
SELECT
    employee_id,
    name,
    birth_date,
    nationality,
    hiring_date,
    graduation_grade_percentage,
    address,
    mobile_number
FROM tmp_employees
WHERE hiring_date >= '2010-07-01'
  AND DATEDIFF(YEAR, birth_date, hiring_date) >= 21;


/* =====================
   2. Reports
   ===================== */

/* 1. New hiring in last month */
SELECT employee_id, name
FROM employees
WHERE hiring_date >= DATEADD(MONTH, -1, GETDATE());

/* 2. New promotions in last month */
SELECT e.employee_id, e.name
FROM promotions p
JOIN employees e ON p.employee_id = e.employee_id
WHERE p.promotion_date >= DATEADD(MONTH, -1, GETDATE());

/* 3. Managers leading less than two resources */
SELECT m.employee_id, m.name
FROM employees m
JOIN employee_hierarchy h ON m.employee_id = h.manager_id
GROUP BY m.employee_id, m.name
HAVING COUNT(h.employee_id) < 2;

/* 4. Youngest ten employees */
SELECT TOP 10 employee_id, name
FROM employees
ORDER BY birth_date DESC;

/* 5. Grades higher than 95% */
SELECT employee_id, name
FROM employees
WHERE graduation_grade_percentage > 95;

/* 6. Promoted more than once in last year */
SELECT e.employee_id, e.name
FROM promotions p
JOIN employees e ON p.employee_id = e.employee_id
WHERE p.promotion_date >= DATEADD(YEAR, -1, GETDATE())
GROUP BY e.employee_id, e.name
HAVING COUNT(*) > 1;

/* 7. Stayed in position less than 6 months in last year */
SELECT e.employee_id, e.name
FROM promotions p
JOIN employees e ON p.employee_id = e.employee_id
WHERE p.promotion_date >= DATEADD(YEAR, -1, GETDATE())
  AND DATEDIFF(MONTH, p.start_date, p.end_date) < 6;

/* 8. All employees and their managers */
SELECT e.employee_id, e.name, m.employee_id AS manager_id, m.name AS manager_name
FROM employees e
LEFT JOIN employee_hierarchy h ON e.employee_id = h.employee_id
LEFT JOIN employees m ON h.manager_id = m.employee_id;

/* 9. Tasks with no assignments */
SELECT task_id, description
FROM tasks
WHERE task_id NOT IN (SELECT task_id FROM task_assignments);

/* 10. Employees not assigned to any tasks */
SELECT e.employee_id, e.name
FROM employees e
WHERE e.employee_id NOT IN (SELECT employee_id FROM task_assignments);
