DROP TABLE IF EXISTS Courses;

CREATE TABLE Courses (
  student  VARCHAR(50),
  class    VARCHAR(50),
  PRIMARY KEY (student, class)
);

INSERT INTO Courses (student, class) VALUES
  ('A', 'Math'),
  ('B', 'English'),
  ('C', 'Math'),
  ('D', 'Biology'),
  ('E', 'Math'),
  ('F', 'Computer'),
  ('G', 'Math'),
  ('H', 'Math'),
  ('I', 'Math');
