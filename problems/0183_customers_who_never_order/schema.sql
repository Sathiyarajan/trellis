DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Customers;

CREATE TABLE Customers (
  id    INT PRIMARY KEY,
  name  VARCHAR(50)
);

CREATE TABLE Orders (
  id          INT PRIMARY KEY,
  customerId  INT
);

INSERT INTO Customers (id, name) VALUES
  (1, 'Joe'),
  (2, 'Henry'),
  (3, 'Sam'),
  (4, 'Max');

INSERT INTO Orders (id, customerId) VALUES
  (1, 3),
  (2, 1);
