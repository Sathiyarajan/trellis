DROP TABLE IF EXISTS Logins;
DROP TABLE IF EXISTS Accounts;

CREATE TABLE Accounts (
  id    INT PRIMARY KEY,
  name  VARCHAR(50)
);

CREATE TABLE Logins (
  id          INT,
  login_date  DATE,
  PRIMARY KEY (id, login_date)
);

INSERT INTO Accounts (id, name) VALUES
  (1, 'Winston'),
  (2, 'Jonathan'),
  (3, 'Annabelle'),
  (4, 'Sally');

-- id 1: five consecutive days -> qualifies
INSERT INTO Logins (id, login_date) VALUES
  (1, '2020-05-30'),
  (1, '2020-05-31'),
  (1, '2020-06-01'),
  (1, '2020-06-02'),
  (1, '2020-06-03');

-- id 2: single day -> does not qualify
INSERT INTO Logins (id, login_date) VALUES
  (2, '2020-06-23');

-- id 3: three consecutive days only -> does not qualify
INSERT INTO Logins (id, login_date) VALUES
  (3, '2020-06-01'),
  (3, '2020-06-02'),
  (3, '2020-06-03');

-- id 4: five consecutive days -> qualifies
INSERT INTO Logins (id, login_date) VALUES
  (4, '2020-07-01'),
  (4, '2020-07-02'),
  (4, '2020-07-03'),
  (4, '2020-07-04'),
  (4, '2020-07-05');
