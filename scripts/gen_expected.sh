#!/usr/bin/env bash
# Dev-only helper: (re)generates expected.csv for a problem by actually
# running its reference solution.sql against schema.sql in MySQL.
# Not part of the practice loop — used while authoring problems.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target="${1:?usage: gen_expected.sh <problem-folder-name>}"
dir="$ROOT_DIR/problems/$target"
[[ -d "$dir" ]] || { echo "no such folder: $dir"; exit 1; }

db="p_${target%%_*}"

docker compose -f "$ROOT_DIR/docker-compose.yml" exec -T -e MYSQL_PWD=root mysql \
  mysql -uroot -e "DROP DATABASE IF EXISTS $db; CREATE DATABASE $db;"
docker compose -f "$ROOT_DIR/docker-compose.yml" exec -T -e MYSQL_PWD=root mysql \
  mysql -uroot "$db" < "$dir/schema.sql"
docker compose -f "$ROOT_DIR/docker-compose.yml" exec -T -e MYSQL_PWD=root mysql \
  mysql -uroot --batch --raw -D "$db" < "$dir/solution.sql" | tr '\t' ',' > "$dir/expected.csv"

echo "Wrote $dir/expected.csv:"
cat "$dir/expected.csv"
