SHELL := /bin/bash

up:
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f mysql

cli:
	docker exec -it clashdb-mysql mysql -uroot -proot clashdb

seed:
	docker exec -i clashdb-mysql mysql -uroot -proot clashdb < sql/seed.sql

queries:
	docker exec -i clashdb-mysql mysql -uroot -proot clashdb < sql/queries.sql

analytics:
	docker exec -i clashdb-mysql mysql -uroot -proot clashdb < sql/analytics.sql
