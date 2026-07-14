WITH all_friends AS (
  SELECT user1_id AS user_id, user2_id AS friend_id FROM Friendship
  UNION ALL
  SELECT user2_id AS user_id, user1_id AS friend_id FROM Friendship
)
SELECT
  f.user1_id,
  f.user2_id,
  COUNT(*) AS common_friends
FROM Friendship f
JOIN all_friends af1 ON af1.user_id = f.user1_id
JOIN all_friends af2 ON af2.user_id = f.user2_id AND af2.friend_id = af1.friend_id
GROUP BY f.user1_id, f.user2_id
HAVING COUNT(*) >= 3
ORDER BY f.user1_id, f.user2_id;
