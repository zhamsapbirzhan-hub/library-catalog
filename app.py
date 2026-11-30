import streamlit as st
import psycopg2
import pandas as pd

# 1. Connect to the database (credentials come from secrets.toml)
@st.cache_resource
def get_connection():
    return psycopg2.connect(**st.secrets["postgres"])

conn = get_connection()

# 2. Title and search field
st.title("📚 KBTU Library")
search = st.text_input("Search books by title")

# 3. Books + status: a book is on loan if it has a loan with no return date
with conn.cursor() as cur:
    cur.execute(
        """
        SELECT b.book_id,
               b.title,
               b.genre,
               EXTRACT(YEAR FROM b.publish_year)::int,
               CASE WHEN l.loan_id IS NULL THEN '✅ Available'
                    ELSE '❌ On loan' END
        FROM books b
        LEFT JOIN loans l
               ON l.book_id = b.book_id
              AND l.return_date IS NULL
        WHERE b.title ILIKE %s
        ORDER BY b.title
        """,
        (f"%{search}%",),
    )
    rows = cur.fetchall()

# 4. Show the result as a table
df = pd.DataFrame(rows, columns=["ID", "Title", "Genre", "Year", "Status"])

only_free = st.checkbox("Show available books only")
if only_free:
    df = df[df["Status"] == "✅ Available"]

st.write(f"Books found: {len(df)}")
st.dataframe(df, hide_index=True)