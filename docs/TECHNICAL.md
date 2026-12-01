# Technical Documentation — Library Catalog and Lending System

Group project for Databases (KBTU, Fall 2026). Authors: Birzhan Zhamsap, Sabina Muratbek.

## 1. Architecture

```
Browser (localhost:8501)
        │  HTTP
        ▼
Streamlit app (Python)          app.py, pages/*.py
        │  psycopg2, parameterized SQL
        ▼
PostgreSQL 18 — database "library"
        tables, view, index, PL/pgSQL function, trigger
```

- **Frontend and backend in one process.** Streamlit runs the Python code on the server
  and renders the page in the browser. There is no separate REST API: each page runs its
  SQL directly through psycopg2.
- **Connection.** `psycopg2.connect(**st.secrets["postgres"])`, cached with
  `@st.cache_resource`, so one connection is reused across reruns.
- **Business rules in the database.** The late-return fine is created by a trigger, not by
  the app, so the rule holds no matter which client changes `loans`.

## 2. Repository structure

| Path | Purpose |
|------|---------|
| `app.py` | Catalog page: search, status of each book, Return a book form |
| `pages/1_Dashboard.py` | Key numbers, loans by genre, top 10 borrowed books |
| `pages/2_Borrow_a_book.py` | Creates a loan (INSERT into `loans`) |
| `pages/3_Fines.py` | Fines with book and member (JOIN of 4 tables), mark as paid |
| `sql/library_dump.sql` | Full dump: tables, constraints, data, view, function, trigger |
| `sql/objects.sql` | View, index, function and trigger on their own |
| `requirements.txt` | Python dependencies |
| `.gitignore` | Excludes `.venv/`, `__pycache__/` and `.streamlit/secrets.toml` |

## 3. Database schema

| Table | Key columns | Relationships |
|-------|-------------|---------------|
| `books` | `book_id` PK, title, genre, publish_year | — |
| `authors` | `author_id` PK | — |
| `authors_book` | book_id, author_id | FK to `books` and `authors` (many-to-many) |
| `members` | `member_id` PK, full_name, email (UNIQUE), phone | — |
| `loans` | `loan_id` PK, book_id, member_id, loan_date, due_date, return_date | FK to `books` and `members`; open loan = `return_date IS NULL` |
| `fines` | `fine_id` PK, loan_id, amount, paid | FK to `loans` |
| `reservation` | reservation_id PK, book_id, member_id | FK to `books` and `members` |

The ER diagram and normalization notes are in the project report (sections 3–5).

### Database objects

- **View `books_on_loan`** — books whose loan has no return date. Used by the Dashboard.
- **Index `idx_loans_book_id`** on `loans(book_id)` — PostgreSQL does not index foreign keys
  automatically. EXPLAIN ANALYZE results are in the report (section 7.2).
- **Function `calc_fine(loan_id)`** — 50 tenge per day after the due date; raises an
  exception if the loan does not exist.
- **Trigger `loans_late_return_fine`** — `AFTER UPDATE OF return_date ON loans`. Inserts a
  fine when an open loan is returned late and the loan has no fine yet.

## 4. How the app talks to the database

Example: **Return a book** (`app.py`).

1. The user selects an open loan and a return date and clicks *Return book*.
2. The app runs `UPDATE loans SET return_date = %s WHERE loan_id = %s` with the values as parameters.
3. `conn.commit()` makes the change permanent.
4. The trigger fires and inserts a row into `fines` using `calc_fine`.
5. The app runs `SELECT amount FROM fines WHERE loan_id = %s` and shows the result.
6. On any error the app calls `conn.rollback()` and shows the error message.

| Page | Reads | Writes |
|------|-------|--------|
| Catalog (`app.py`) | books LEFT JOIN open loans | UPDATE `loans.return_date` |
| Dashboard | COUNT on books, members, `books_on_loan`; SUM of unpaid fines; GROUP BY genre | — |
| Borrow a book | books without an open loan, members | INSERT into `loans` |
| Fines | fines JOIN loans, books, members | UPDATE `fines.paid` |

## 5. Security

- **SQL injection:** every user value is passed as a parameter (`%s`), never concatenated into SQL.
- **Secrets:** database credentials live in `.streamlit/secrets.toml`, which is in `.gitignore`.
- **Data integrity:** primary and foreign keys, CHECK constraints, UNIQUE email; the app also
  checks that the due date is not before the loan date and offers only available books.
- **Limitations:** there is no login yet, so anyone who can open the app can change data.
  Next step: user login and a dedicated PostgreSQL role with only the rights the app needs.

## 6. Installation

Requirements: Python 3.10+, PostgreSQL (tested on 18).

```bash
# 1. Create the database and load the dump
createdb -U postgres library
psql -U postgres -d library -f sql/library_dump.sql

# 2. Install dependencies
python -m venv .venv
.venv\Scripts\activate          # Windows (Linux/macOS: source .venv/bin/activate)
pip install -r requirements.txt
```

3. Create `.streamlit/secrets.toml`:

```toml
[postgres]
host = "localhost"
port = 5432
dbname = "library"
user = "your_user"
password = "your_password"
```

4. Run: `streamlit run app.py` and open http://localhost:8501.

## 7. Testing

Tests were run by hand against the real database.

| Test | Steps | Expected result |
|------|-------|-----------------|
| Function | `SELECT calc_fine(103);` (due 2026-11-10, returned 2026-11-20) | 500 |
| Trigger | Set a late `return_date` on an open loan | New row in `fines`, `paid = false` |
| Trigger, no duplicate | Update the same loan again | No second fine |
| Borrow | Borrow an available book on the Borrow page | New loan; the book shows *On loan* |
| Return | Return it late on the catalog page | Message with the fine created by the trigger |
| Pay | Mark the fine as paid on the Fines page | Fine disappears from the unpaid list; Dashboard total drops |
| Validation | Due date before loan date | Error message, nothing inserted |
| Database down | Stop PostgreSQL and open the app | Connection error shown, no data written |

## 8. Known limitations

- No authentication or roles in the app.
- Runs locally; not deployed to a public server.
- With about 100 rows per table, the index does not change the query plan.
