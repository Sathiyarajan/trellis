DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Products;

CREATE TABLE Customers (
  customer_id  INT PRIMARY KEY,
  name         VARCHAR(50)
);

CREATE TABLE Products (
  product_id    INT PRIMARY KEY,
  product_name  VARCHAR(50),
  price         INT
);

CREATE TABLE Orders (
  order_id     INT PRIMARY KEY,
  order_date   DATE,
  customer_id  INT,
  product_id   INT
);

INSERT INTO Customers (customer_id, name) VALUES
  (1, 'Alice'),
  (2, 'Bob');

INSERT INTO Products (product_id, product_name, price) VALUES
  (10, 'Keyboard', 50),
  (20, 'Mouse', 20);

-- Alice: Keyboard x3, Mouse x1 -> Keyboard wins outright
INSERT INTO Orders (order_id, order_date, customer_id, product_id) VALUES
  (1, '2022-01-01', 1, 10),
  (2, '2022-01-02', 1, 10),
  (3, '2022-01-03', 1, 10),
  (4, '2022-01-04', 1, 20);

-- Bob: Keyboard x2, Mouse x2 -> tie, both returned
INSERT INTO Orders (order_id, order_date, customer_id, product_id) VALUES
  (5, '2022-02-01', 2, 10),
  (6, '2022-02-02', 2, 10),
  (7, '2022-02-03', 2, 20),
  (8, '2022-02-04', 2, 20);
