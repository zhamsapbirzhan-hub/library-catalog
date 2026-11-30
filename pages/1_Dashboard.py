import streamlit as st
import pandas as pd
import psycopg2

st.set_page_config(page_title="Dashboard", layout="wide")


@st.cache_resource
def get_connection():
    return psycopg2.connect(**st.secrets["postgres"])


conn = get_connection()


def query(sql):
    try:
        with conn.cursor() as cur:
            cur.execute(sql)
            cols = [d[0] for d in cur.description]
            rows = cur.fetchall()
        conn.commit()
        return pd.DataFrame(rows, columns=cols)
    except Exception:
        conn.rollback()
        raise


st.title("Library dashboard")

# Key numbers (the "on loan" number is read from the view books_on_loan)
total_books = int(query("SELECT COUNT(*) FROM books").iloc[0, 0])
on_loan = int(query("SELECT COUNT(*) FROM books_on_loan").iloc[0, 0])
members = int(query("SELECT COUNT(*) FROM members").iloc[0, 0])
unpaid = query("SELECT COALESCE(SUM(amount), 0) FROM fines WHERE paid = false").iloc[0, 0]

c1, c2, c3, c4 = st.columns(4)
c1.metric("Books in catalog", total_books)
c2.metric("Books on loan", on_loan)
c3.metric("Members", members)
c4.metric("Unpaid fines (tenge)", f"{float(unpaid):,.0f}")

left, right = st.columns(2)

with left:
    st.subheader("Loans by genre")
    genres = query(
        """
        SELECT b.genre, COUNT(*) AS loans
        FROM loans l
        JOIN books b ON b.book_id = l.book_id
        GROUP BY b.genre
        ORDER BY loans DESC
        """
    )
    st.bar_chart(genres.set_index("genre"))

with right:
    st.subheader("Top 10 most borrowed books")
    top = query(
        """
        SELECT b.title AS "Title", COUNT(*) AS "Times borrowed"
        FROM loans l
        JOIN books b ON b.book_id = l.book_id
        GROUP BY b.title
        ORDER BY COUNT(*) DESC, b.title
        LIMIT 10
        """
    )
    st.dataframe(top, hide_index=True, use_container_width=True)
