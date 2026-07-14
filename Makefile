.PHONY: up down test test-all watch new logs reset

up:
	docker compose up -d

down:
	docker compose down

test:
	./scripts/run.sh $(P)

test-all:
	./scripts/run.sh all

watch:
	./scripts/watch.sh $(P)

new:
	./scripts/new_problem.sh $(N) $(S)

logs:
	docker compose logs -f mysql

reset:
	docker compose down -v
