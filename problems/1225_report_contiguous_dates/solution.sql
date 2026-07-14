WITH combined AS (
  SELECT fail_date AS d, 'failed' AS state
  FROM Failed
  WHERE fail_date BETWEEN '2019-01-01' AND '2019-12-31'
  UNION ALL
  SELECT success_date AS d, 'succeeded' AS state
  FROM Succeeded
  WHERE success_date BETWEEN '2019-01-01' AND '2019-12-31'
),
grp AS (
  SELECT
    d,
    state,
    DATE_SUB(d, INTERVAL ROW_NUMBER() OVER (PARTITION BY state ORDER BY d) DAY) AS grp_key
  FROM combined
)
SELECT state AS period_state, MIN(d) AS start_date, MAX(d) AS end_date
FROM grp
GROUP BY state, grp_key
ORDER BY start_date;
