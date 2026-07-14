DROP TABLE IF EXISTS Queue;

CREATE TABLE Queue (
  person_id    INT PRIMARY KEY,
  person_name  VARCHAR(50),
  weight       INT,
  turn         INT UNIQUE
);

INSERT INTO Queue (person_id, person_name, weight, turn) VALUES
  (5, 'Alice',     250, 1),
  (4, 'Bob',       175, 2),
  (3, 'Alex',      350, 3),
  (6, 'John Cena', 400, 4),
  (1, 'Winston',   500, 5),
  (2, 'Marie',     200, 6);
