# SPEC: trellis — Spec-Driven Practice Harness

## Purpose
Build a local WSL Ubuntu project that lets me practice the 24 core-pattern
LeetCode SQL problems against a **real MySQL instance running in Docker**
(not SQLite), with sample data pre-loaded per problem, a spec file per
problem, and a fast edit-run-fix loop.

## Non-negotiable requirements

1. **Docker MySQL**, not SQLite — problems must run against actual MySQL
   syntax/semantics (window functions, DATE functions, etc. must behave
   the way LeetCode's judge behaves).
2. One folder per problem containing:
   - `spec.md` — problem statement, difficulty, pattern name, edge cases
   - `schema.sql` — `DROP TABLE IF EXISTS` + `CREATE TABLE` + `INSERT` sample data
   - `solution.sql` — the query to edit (starts as a TODO stub)
   - `expected.csv` — expected output for the sample data
3. A **runner script** that:
   - Connects to the Dockerized MySQL instance
   - Loads `schema.sql` for a given problem (or all problems, each in its
     own schema/database to avoid table name collisions)
   - Executes `solution.sql`
   - Diffs actual output against `expected.csv`
   - Prints PASS/FAIL with a diff on failure
4. A **watch/loop command** (`entr`-based) that re-runs a single problem's
   test automatically every time `solution.sql` is saved.
5. `docker-compose.yml` that:
   - Spins up MySQL 8
   - Auto-loads all problem schemas on container startup (via
     `docker-entrypoint-initdb.d`) OR on-demand via the runner — pick
     one and document it clearly in the README
   - Exposes the standard MySQL port so I can also connect with a GUI
     client (TablePlus/DBeaver) if I want to poke around manually
6. `README.md` documenting:
   - Prereqs (Docker Desktop + WSL2 integration, or Docker Engine in WSL)
   - `docker compose up -d` to start MySQL
   - How to run one problem, all problems, and watch mode
   - How to add a new problem (scaffold script)
   - How to tear down / reset the database
7. The 24 core-pattern problems (list below) must all be scaffolded with
   real schema + real expected output — not empty stubs — so the project
   is immediately usable, and `solution.sql` for each should contain a
   **working reference solution** so I can verify the harness itself
   before I start practicing (I will blank these out myself once I
   confirm the harness works).

## The 24 problems (pattern → LeetCode #)

1. Basic WHERE filtering — 595
2. Anti-join (LEFT JOIN + IS NULL) — 183
3. Basic INNER JOIN — 1068
4. String functions — 1667
5. GROUP BY + HAVING — 596
6. GROUP BY + ORDER BY + LIMIT (top-N) — 586
7. Subquery LIMIT/OFFSET (Nth value) — 177
8. Ranking via correlated subquery — 178
9. GROUP BY + correlated subquery (per-group max) — 184
10. CASE + conditional aggregation — 1211
11. Self join (row-to-row) — 181
12. Self join for consecutive rows — 180
13. PARTITION BY + RANK (top-N per group) — 185
14. Running/cumulative SUM (window function) — 1204
15. Self join on date/time ranges — 1454
16. Gaps-and-islands (contiguous grouping) — 1225
17. Normalizing unordered pairs (LEAST/GREATEST) — 1699
18. Mutual/bidirectional self join — 1949
19. Pivot via CASE + SUM — 1179
20. Unpivot via UNION ALL — 1795
21. CTE + window function + tie handling — 1596
22. Multi-condition WHERE + rate calc — 262
23. Correlated subquery vs global aggregate — 615
24. Gaps-and-islands with 3-way self join (streaks) — 601

## Out of scope (do not build)
- Auth/user accounts, web UI, hosted deployment
- Any pattern/problem outside the 24 listed above
- CI pipeline (can be a future iteration)

## Acceptance criteria
- `docker compose up -d` brings up a healthy MySQL container with no manual steps
- Running the "test all" command against the untouched reference solutions
  reports 24/24 PASS
- Blanking out any one `solution.sql` and running that problem's test
  reports FAIL with a clear diff (proves the harness actually checks output,
  not just "query ran without error")
- Watch mode re-runs within ~1s of saving `solution.sql`
- README is sufficient for someone with no prior context to get from
  `git clone` to their first PASS in under 5 minutes
