DROP TABLE IF EXISTS Friendship;

CREATE TABLE Friendship (
  user1_id  INT,
  user2_id  INT,
  PRIMARY KEY (user1_id, user2_id)
);

-- Users 1-5 form a complete friend group (K5): every pair among them
-- shares exactly 3 mutual friends (the other 3 members of the group).
INSERT INTO Friendship (user1_id, user2_id) VALUES
  (1, 2), (1, 3), (1, 4), (1, 5),
  (2, 3), (2, 4), (2, 5),
  (3, 4), (3, 5),
  (4, 5);

-- Users 6 and 7 are friends but share no mutual friends -> below threshold.
INSERT INTO Friendship (user1_id, user2_id) VALUES
  (6, 7);
