SELECT DISTINCT a.id, a.name
FROM Logins l1
JOIN Logins l2
  ON l1.id = l2.id
  AND DATEDIFF(l2.login_date, l1.login_date) BETWEEN 0 AND 4
JOIN Accounts a ON a.id = l1.id
GROUP BY a.id, a.name, l1.id, l1.login_date
HAVING COUNT(DISTINCT l2.login_date) = 5;
