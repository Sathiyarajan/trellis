WITH monthly AS (
  SELECT
    DATE_FORMAT(s.pay_date, '%Y-%m') AS pay_month,
    e.department_id,
    s.amount
  FROM Salary s
  JOIN Employee e ON e.employee_id = s.employee_id
),
company_avg AS (
  SELECT pay_month, AVG(amount) AS company_avg
  FROM monthly
  GROUP BY pay_month
),
dept_avg AS (
  SELECT pay_month, department_id, AVG(amount) AS dept_avg
  FROM monthly
  GROUP BY pay_month, department_id
)
SELECT
  d.pay_month,
  d.department_id,
  CASE
    WHEN d.dept_avg > c.company_avg THEN 'higher'
    WHEN d.dept_avg < c.company_avg THEN 'lower'
    ELSE 'same'
  END AS comparison
FROM dept_avg d
JOIN company_avg c ON c.pay_month = d.pay_month
ORDER BY d.pay_month, d.department_id;
