# trellis

Practice the 24 core-pattern LeetCode SQL problems against a real
**MySQL 8** instance running in Docker — real window functions, real
`DATE_FORMAT`, real `ONLY_FULL_GROUP_BY` behavior, none of the
"it works in SQLite but the judge disagrees" surprises.

Each problem has its own folder with a fresher-friendly `README.md`,
runnable `schema.sql` (DDL + sample data), a working reference
`solution.sql`, and the `expected.csv` it should produce. A test runner
loads the schema, runs your query, and diffs the output. A watch mode
reruns automatically every time you save.

## Prereqs

- Docker Desktop with WSL2 integration, or Docker Engine installed
  directly in WSL — either way, `docker` and `docker compose` must work
  from your WSL shell.
- Nothing else. The runner talks to MySQL through
  `docker compose exec`, so no MySQL client needs to be installed on
  the host. (`entr` is optional — see "Watch mode" below.)

## Quick start

```bash
cd ~/projects/trellis         # project root
docker compose up -d          # start MySQL (first run pulls the image)
scripts/run.sh all            # or: make test-all  -- expect 24/24 PASS
scripts/run.sh 0595           # run a single problem, e.g. Big Countries
scripts/watch.sh 0595         # live-reload while you edit solution.sql
```

You should see `PASS` for every problem the first time you run
`test-all` — the reference solutions are pre-loaded. Once you've
confirmed the harness works, open a problem's `solution.sql` and
replace the reference query with your own attempt (or blank it out and
solve it from scratch using the problem's `README.md`).

## How the database is loaded

Each problem gets its **own database** (`p_<number>`, e.g. `p_0595`),
created fresh by the runner every time you run that problem — not
pre-loaded via `docker-entrypoint-initdb.d`. This was a deliberate
choice over auto-loading all 24 schemas at container startup:

- adding or editing a problem never requires restarting/recreating the
  container
- there's no risk of 24 problems' table names colliding in one shared
  database
- `scripts/run.sh <problem>` is always self-contained: schema load +
  query + diff, in one command

The tradeoff: every run reloads that problem's schema from scratch
(a few sample rows — this is instant), rather than reusing
already-loaded data. For a practice harness this is the right trade.

## Running problems

```bash
scripts/run.sh 0595            # match by numeric prefix
scripts/run.sh 0595_big_countries   # or the full folder name
scripts/run.sh all             # run all 24, print PASS/FAIL per problem

# equivalent Makefile shortcuts:
make test P=0595
make test-all
```

On `FAIL`, the runner prints the expected output, the actual output,
and a `diff` between them (rows are sorted before comparing, so row
order never causes a false failure — only actual content differences
do).

## Watch mode

```bash
scripts/watch.sh 0595
# or: make watch P=0595
```

Edit that problem's `solution.sql`, save, and the test reruns
automatically. This uses [`entr`](https://eradman.com/entrproject/) if
it's installed (instant reruns); otherwise it falls back to a
0.3-second poll loop, which is not installed by default in this
environment because installing it requires interactive `sudo` — see
`LEARNING.md`. Either way, reruns happen well within ~1 second of
saving. To get the instant version:

```bash
sudo apt install entr
```

## Adding a new problem

```bash
scripts/new_problem.sh 620 not_boring_movies
# or: make new N=620 S=not_boring_movies
```

This scaffolds `problems/0620_not_boring_movies/` with template
`README.md`, `schema.sql`, `solution.sql`, and an empty `expected.csv`.
Fill in the schema and a correct reference query, then generate the
expected output by actually running it:

```bash
scripts/gen_expected.sh 0620_not_boring_movies
```

This loads `schema.sql`, runs `solution.sql`, and writes the real
output to `expected.csv` — the same way every problem in this repo was
authored (see `LEARNING.md`). Never hand-write `expected.csv`; always
generate it from a real run, or a mistaken hand calculation becomes an
invisible bug baked into the "ground truth."

## Tearing down / resetting

```bash
docker compose down            # stop the container, keep data volume
docker compose down -v         # stop and wipe all data (full reset)
# or: make down / make reset
```

## Project layout

```
docker-compose.yml         MySQL 8 container definition
Makefile                   thin wrapper around scripts/
scripts/
  run.sh                   test runner (single problem or "all")
  watch.sh                 auto-rerun on save
  new_problem.sh            scaffold a new problem folder
  gen_expected.sh           (dev-only) regenerate expected.csv from a real run
problems/
  NNNN_slug/
    README.md               problem statement, schema, edge cases, hints
    schema.sql              DROP TABLE IF EXISTS + CREATE TABLE + INSERT
    solution.sql             the query — starts as a working reference,
                              blank it out yourself once you've confirmed
                              the harness works, per problem
    expected.csv             output of the reference solution
LEARNING.md                 issues hit while building this, and how they
                             were resolved — read before you extend the
                             harness itself
SPEC.md                     the original spec this project was built from
```

## The 24 problems

| # | Problem | Pattern |
|---|---------|---------|
| 595 | Big Countries | Basic WHERE filtering |
| 183 | Customers Who Never Order | Anti-join (LEFT JOIN + IS NULL) |
| 1068 | Product Sales Analysis I | Basic INNER JOIN |
| 1667 | Fix Names in a Table | String functions |
| 596 | Classes More Than 5 Students | GROUP BY + HAVING |
| 586 | Customer Placing the Largest Number of Orders | GROUP BY + ORDER BY + LIMIT (top-N) |
| 177 | Nth Highest Salary | Subquery LIMIT/OFFSET |
| 178 | Rank Scores | Ranking via correlated subquery |
| 184 | Department Highest Salary | GROUP BY + correlated subquery (per-group max) |
| 1211 | Queries Quality and Percentage | CASE + conditional aggregation |
| 181 | Employees Earning More Than Their Managers | Self join (row-to-row) |
| 180 | Consecutive Numbers | Self join for consecutive rows |
| 185 | Department Top Three Salaries | PARTITION BY + RANK (top-N per group) |
| 1204 | Last Person to Fit in the Bus | Running/cumulative SUM (window function) |
| 1454 | Active Users | Self join on date ranges |
| 1225 | Report Contiguous Dates | Gaps-and-islands |
| 1699 | Number of Calls Between Two Persons | Normalizing unordered pairs (LEAST/GREATEST) |
| 1949 | Strong Friendship | Mutual/bidirectional self join |
| 1179 | Reformat Department Table | Pivot via CASE + SUM |
| 1795 | Rearrange Products Table | Unpivot via UNION ALL |
| 1596 | Most Frequently Ordered Products for Each Customer | CTE + window function + tie handling |
| 262 | Trips and Users | Multi-condition WHERE + rate calc |
| 615 | Average Salary: Departments VS Company | Correlated subquery vs global aggregate |
| 601 | Human Traffic of Stadium | Gaps-and-islands, 3-way self join (streaks) |
# trellis
