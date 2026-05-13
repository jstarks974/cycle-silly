# Cycle Silly

A Flask + MySQL web application for managing a fictional chain of cycling
gyms. The app supports full CRUD over five related entities and uses
stored procedures for every write operation, enforcing business rules at
the database layer.

![App screenshot — home page with entity cards](docs/home.png)

## Highlights

- **Normalized relational schema** with five tables, foreign-key
  cascades, and a many-to-many join table (`Registrations` between
  `Members` and `Classes`).
- **All writes go through stored procedures** (`sp_create_*`,
  `sp_update_*`, `sp_delete_*`) so validation and referential rules live
  next to the data — including the cross-entity rule that a member can
  only register for classes at their home location.
- **Flask blueprint architecture** — one module per entity, plus a
  shared `db` helper that owns connection lifecycle and stored-procedure
  result-set draining.
- **Server-rendered Jinja templates** with a small amount of progressive
  JavaScript for cascading dropdowns (e.g. picking a location filters
  the trainer list via a JSON endpoint).
- **No SQL injection** — every query uses parameterized statements or
  stored-procedure calls; no string concatenation of user input.

## Stack

| Layer    | Tech                                     |
|----------|------------------------------------------|
| Backend  | Python 3.10+, Flask 3, mysqlclient       |
| Database | MySQL 8 (stored procedures, FK cascades) |
| Frontend | Server-rendered Jinja2 + vanilla JS      |
| Styling  | Custom CSS with design tokens, responsive|

## Schema

```
Locations  ──┬──< Trainers ──< Classes >── Registrations >── Members ──┐
             │                                                          │
             └──────────────────────────────────────────────────────────┘
```

- `Locations` — a city/state where Cycle Silly operates a gym.
- `Trainers` — instructors, each assigned to one location.
- `Members` — customers, each with a home location.
- `Classes` — cycling sessions held at one location, taught by one
  trainer who must also be at that location.
- `Registrations` — the M:N join: a member enrolled in a class. The
  member's location must match the class's location.

See [`sql/01_schema.sql`](sql/01_schema.sql) for the full DDL.

## Project layout

```
cycle-silly/
├── app/
│   ├── __init__.py          # Flask app factory
│   ├── db.py                # Connection + stored-procedure helpers
│   ├── routes/
│   │   ├── _helpers.py      # Error handling, input parsing
│   │   ├── home.py
│   │   ├── locations.py
│   │   ├── trainers.py
│   │   ├── members.py
│   │   ├── classes.py
│   │   ├── registrations.py
│   │   └── admin.py         # Reset-database action
│   ├── static/
│   │   └── style.css
│   └── templates/           # Jinja2 templates, one per entity
├── sql/
│   ├── 01_schema.sql        # Table definitions
│   ├── 02_procedures.sql    # All stored procedures
│   └── 03_seed.sql          # Demo data + sp_load_sillydb()
├── run.py                   # Dev entry point
├── requirements.txt
└── .env.example
```

## Running locally

### 1. Database

Create a database and a user, then load the schema, procedures, and seed
data:

```bash
mysql -u root -p -e "CREATE DATABASE cycle_silly CHARACTER SET utf8mb4;"
mysql -u root -p -e "CREATE USER 'cycle_silly'@'localhost' IDENTIFIED BY 'change-me';"
mysql -u root -p -e "GRANT ALL ON cycle_silly.* TO 'cycle_silly'@'localhost';"

mysql -u cycle_silly -p cycle_silly < sql/01_schema.sql
mysql -u cycle_silly -p cycle_silly < sql/02_procedures.sql
mysql -u cycle_silly -p cycle_silly < sql/03_seed.sql
```

### 2. Application

```bash
python -m venv .venv
source .venv/bin/activate         # Windows: .venv\Scripts\activate
pip install -r requirements.txt

cp .env.example .env              # then edit .env with your DB credentials

python run.py
```

The app will be available at <http://localhost:5528>.

### Note on `mysqlclient`

`mysqlclient` is a C extension and needs the MySQL client library and
build tools at install time.

- **macOS:** `brew install mysql-client pkg-config`
- **Debian/Ubuntu:** `sudo apt install default-libmysqlclient-dev build-essential pkg-config`
- **Windows:** install a pre-built wheel via
  `pip install mysqlclient` (modern pip + Python builds work directly)
  or use WSL.

## Resetting demo data

The header has a **Reset DB** button which calls `sp_load_sillydb()` and
re-seeds the demo data — handy when poking at the app or doing a demo.

## Design notes

- **Stored procedures.** The course assignment
  required procedures, but they paid off: business rules like
  "trainer.location must equal class.location" live in one place rather
  than being duplicated across every route. The Flask layer just calls
  procedures and routes the status string to a redirect.
- **Cascading deletes.** Deleting a `Location` removes its trainers,
  members, classes, and registrations via FK cascade. The UI makes
  this clear in the confirmation prompt.
- **Cascading dropdowns via API endpoints.** When you pick a location
  on the New Class form, the page calls `/api/trainers/<location_id>`
  and rebuilds the trainer dropdown.
- **Connection lifecycle.** `app/db.py` exposes a context-managed
  `get_connection()` and a `call_proc()` helper that drains extra
  result sets before committing. Routes don't have to think about cursors or rollback.

## License

MIT
