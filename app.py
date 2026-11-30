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
# 5. Return a book (writes to the database; the trigger creates a fine if late)
st.subheader("Return a book")

if "msg" in st.session_state:
    st.success(st.session_state.pop("msg"))

with conn.cursor() as cur:
    cur.execute(
        """
        SELECT l.loan_id, b.title, l.due_date
        FROM loans l
        JOIN books b ON b.book_id = l.book_id
        WHERE l.return_date IS NULL
        ORDER BY l.loan_id
        """
    )
    open_loans = cur.fetchall()

if open_loans:
    choice = st.selectbox(
        "Open loans",
        open_loans,
        format_func=lambda r: f"Loan {r[0]}: {r[1]} (due {r[2]})",
    )
    return_on = st.date_input("Return date")
    if st.button("Return book"):
        try:
            with conn.cursor() as cur:
                cur.execute(
                    "UPDATE loans SET return_date = %s WHERE loan_id = %s",
                    (return_on, choice[0]),
                )
            conn.commit()
            with conn.cursor() as cur:
                cur.execute(
                    "SELECT amount FROM fines WHERE loan_id = %s", (choice[0],)
                )
                fine = cur.fetchone()
            msg = f"Loan {choice[0]} returned."
            if fine:
                msg += f" Late return: fine of {fine[0]} was created by the trigger."
            st.session_state["msg"] = msg
            st.rerun()
        except Exception as e:
            conn.rollback()
            st.error(f"Could not return the book: {e}")
else:
    st.info("No open loans.")
