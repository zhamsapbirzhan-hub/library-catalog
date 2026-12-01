# Library Catalog and Lending System

Group project for Databases (KBTU).
Authors: Birzhan Zhamsap, Sabina Muratbek.

**Live demo:** https://kbtu-library-catalog.streamlit.app (hosted on Streamlit Community Cloud with a Neon PostgreSQL database; the first load may take a few seconds while the database wakes up).

A web application (Streamlit + PostgreSQL) for browsing a library catalog
and tracking which books are on loan.

## Requirements

- Python 3.10+
- PostgreSQL with a database named `library`
- Packages from `requirements.txt` (streamlit, psycopg2-binary, pandas)

## Setup

1. Install dependencies:

       pip install -r requirements.txt

2. Create the file `.streamlit/secrets.toml` (it is not stored in Git):

       [postgres]
       host = "localhost"
       port = 5432
       dbname = "library"
       user = "your_user"
       password = "your_password"

3. Run the application:

       streamlit run app.py

The app opens in the browser at http://localhost:8501.

## Database

Tables: authors, books, authors_book, members, loans, fines, reservation.
Also includes a view (`books_on_loan`), an index (`idx_loans_book_id`),
a function (`calc_fine`) and a trigger (`loans_late_return_fine`) that
creates a fine automatically when a book is returned late.
