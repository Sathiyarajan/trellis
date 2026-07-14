#!/usr/bin/env bash
# Runs one problem (or all) against the Dockerized MySQL instance and
# diffs the query output against expected.csv. See README.md.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROBLEMS_DIR="$ROOT_DIR/problems"
MYSQL_SERVICE=mysql
MYSQL_USER=root
MYSQL_PASS=root

mysql_exec() {
  # MYSQL_PWD (not -p) avoids mysql's "Using a password on the command
  # line interface can be insecure" warning leaking into captured output.
  docker compose -f "$ROOT_DIR/docker-compose.yml" exec -T -e MYSQL_PWD="$MYSQL_PASS" "$MYSQL_SERVICE" \
    mysql -u"$MYSQL_USER" "$@"
}

run_one() {
  local dir="$1"
  local name db raw actual_header actual_body expected_header expected_body

  name="$(basename "$dir")"
  db="p_${name%%_*}"

  if [[ ! -f "$dir/schema.sql" || ! -f "$dir/solution.sql" || ! -f "$dir/expected.csv" ]]; then
    echo "SKIP  $name (missing schema.sql / solution.sql / expected.csv)"
    return 0
  fi

  mysql_exec -e "DROP DATABASE IF EXISTS $db; CREATE DATABASE $db;" 2>/dev/null

  if ! mysql_exec "$db" < "$dir/schema.sql" 2>/tmp/trellis_schema_err; then
    echo "FAIL  $name (schema.sql failed to load)"
    cat /tmp/trellis_schema_err
    return 1
  fi

  local err_file
  err_file="$(mktemp)"
  raw="$(mysql_exec --batch --raw -D "$db" < "$dir/solution.sql" 2>"$err_file" | tr '\t' ',')"

  if [[ -s "$err_file" ]]; then
    echo "FAIL  $name (solution.sql raised an error)"
    sed 's/^/  /' "$err_file"
    rm -f "$err_file"
    return 1
  fi
  rm -f "$err_file"

  actual_header="$(printf '%s\n' "$raw" | head -n1)"
  actual_body="$(printf '%s\n' "$raw" | tail -n +2 | sort)"

  expected_header="$(head -n1 "$dir/expected.csv")"
  expected_body="$(tail -n +2 "$dir/expected.csv" | sort)"

  if [[ "$actual_header" == "$expected_header" && "$actual_body" == "$expected_body" ]]; then
    echo "PASS  $name"
    return 0
  else
    echo "FAIL  $name"
    echo "  --- expected ---"
    printf '%s\n%s\n' "$expected_header" "$expected_body" | sed 's/^/  /'
    echo "  --- actual ---"
    printf '%s\n%s\n' "$actual_header" "$actual_body" | sed 's/^/  /'
    echo "  --- diff (expected vs actual) ---"
    diff <(printf '%s\n%s\n' "$expected_header" "$expected_body") \
         <(printf '%s\n%s\n' "$actual_header" "$actual_body") | sed 's/^/  /' || true
    return 1
  fi
}

main() {
  local target="${1:-all}"
  local fail=0

  if [[ "$target" == "all" ]]; then
    for dir in "$PROBLEMS_DIR"/*/; do
      run_one "${dir%/}" || fail=1
    done
  else
    local match
    match="$(find "$PROBLEMS_DIR" -maxdepth 1 -type d -name "${target}*" | sort | head -n1)"
    if [[ -z "$match" ]]; then
      echo "No problem folder matching '$target' under $PROBLEMS_DIR"
      exit 1
    fi
    run_one "$match" || fail=1
  fi

  exit $fail
}

main "$@"
