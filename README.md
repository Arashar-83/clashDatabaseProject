[Uploading README.md…]()
# Clash of Clans — Relational Database Modeling (MySQL)

A resume‑grade database modeling project that recreates a simplified **Clash of Clans** schema in **MySQL**, complete with:
- normalized schema (3NF),
- synthetic data generation (10K+ users),
- gameplay analytics queries (troop effectiveness, defense success, quick‑attack rate, etc.),
- ER diagram, and step‑by‑step run instructions.

<p align="center">
  <img src="images/ERD.jpg" alt="ER Diagram" width="640"/>
</p>

## Why this project?
- Demonstrates **data modeling**, **SQL engineering**, and **analytical querying** on a game domain everyone understands.
- Shows your ability to design relationships, constraints, sample data generators, and reporting queries.

## Project Structure
```
clash-of-clans-db/
├─ sql/
│  └─ full_script.sql          # All DDL + seed + queries from the course project
├─ images/
│  └─ ERD.jpg                  # Hand-drawn ER diagram (scanned)
├─ docs/
│  ├─ Normalization.md
│  └─ نرمال سازی و توضیحات کد ها.docx
├─ LICENSE
└─ .gitignore
```

> Tip: In a next commit, split `sql/full_script.sql` into `schema.sql`, `seed.sql`, `queries.sql`, and `analytics.sql` for even cleaner diffs.

## How to Run (MySQL 8+)
1) Create a database and run the full script:
```sql
-- from MySQL client or any GUI (e.g., Workbench):
SOURCE sql/full_script.sql;
```
2) (Optional) If your server prevents `CHECK` constraints, set `sql_mode` accordingly or remove `CHECK` lines before running.

### What’s included
- **Schema DDL**: `User`, `Building`, `UserBuilding`, `Troop`, `UserTroop`, `Attack`, `AttackTroopUsage`, `AttackDestroyedBuildings`, `Wall`, `TownHall`, `UpgradeHistory`.
- **Seeders**: random generators for ~10,000 users, buildings, walls, attacks, and usage logs.
- **Queries/Analytics**: useful reports such as best troops among successful peers, trophy status vs. level, defense strength, and more.

## Featured Queries
- **Top troops used by successful nearby‑level players**
- **Trophy status vs level averages**
- **Quick‑attack share by level (< 60s)**
- **Best troop by total damage per attacker**
- **Resource‑per‑day leaderboards**

(These queries are embedded near the end of `sql/full_script.sql`.)

## Tech Notes
- **Engine**: MySQL 8+
- **Keys/Constraints**: Primary/Foreign keys, uniqueness, and sanity `CHECK`s in schema.
- **Normalization**: All tables designed to 3NF (see `docs/Normalization.md` and the Persian write‑up).

## Resume Highlights (copy for your CV/LinkedIn)
- Designed a relational schema for a Clash‑like game (**10+ tables**, many‑to‑many junctions, analytics tables).
- Wrote **DDL/constraints**, **data generators** (10K random users), and **analysis queries** (CTEs, window functions, aggregates).
- Produced ER diagram and normalization proof (**3NF**).
- Used SQL features: `CTE`, `RANK()`, `CASE`, `CHECK`, composite PKs, and foreign keys.

## Roadmap
- [ ] Split scripts into `schema.sql`, `seed.sql`, `queries.sql`, `analytics.sql`
- [ ] Add indexes for heavy queries + EXPLAIN plans
- [ ] Add sample dashboards (e.g., Metabase/Looker Studio)
- [ ] Dockerize MySQL for one‑command demo
- [ ] Unit tests for queries (e.g., with `pytest-mysql` or `sqldef` diffs)

## License
MIT — see `LICENSE`.

---

> Credits: original coursework SQL and notes provided by the author (Persian). This repo reorganizes them for a clean, public‑facing portfolio.

## Run with Docker (1-minute demo)
```bash
# 1) start MySQL 8.4 and auto-run schema + seed
docker compose up -d
# 2) connect to DB
make cli
# 3) (optional) run reports
make queries
make analytics
```
The official MySQL entrypoint will execute:
- `docker/init/01_schema.sql` → loads `sql/schema.sql`
- `docker/init/02_seed.sql`   → loads `sql/seed.sql`

## Split SQL Layout
```
sql/
├─ schema.sql     # DDL (tables, keys, indexes)
├─ seed.sql       # INSERT seed data
├─ queries.sql    # common reports (SELECT)
└─ analytics.sql  # advanced reports (CTE/window functions)
```
> The original `full_script.sql` is kept for reference but new commits should update the split files.
