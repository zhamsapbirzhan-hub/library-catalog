import datetime
import streamlit as st
import psycopg2

st.set_page_config(page_title="Borrow a book")


@st.cache_resource
def get_connection():
    return psycopg2.connect(**st.secrets["postgres"])


conn = get_connection()


def fetch(sql):
    try:
        with conn.cursor() as cur:
            cur.execute(sql)
            rows = cur.fetchall()
        conn.commit()
        return rows
    except Exception:
        conn.rollback()
        raise


st.title("Borrow a book")

if "borrow_msg" in st.session_state:
    st.success(st.session_state.pop("borrow_msg"))

# Only books that have no open loan can be borrowed
books = fetch(
    """
    SELECT b.book_id, b.title
    FROM books b
    WHERE NOT EXISTS (
        SELECT 1 FROM loans l
        WHERE l.book_id = b.book_id AND l.return_date IS NULL
    )
    ORDER BY b.title
    """
)
members = fetch("SELECT member_id, full_name FROM members ORDER BY full_name")

if not books:
    st.info("All books are on loan.")
else:
    book = st.selectbox(
        "Available book", books, format_func=lambda r: f"{r[1]} (id {r[0]})"
    )
    member = st.selectbox(
        "Member", members, format_func=lambda r: f"{r[1]} (id {r[0]})"
    )
    today = datetime.date.today()
    loan_date = st.date_input("Loan date", today)
    due_date = st.date_input("Due date", today + datetime.timedelta(days=14))

    if st.button("Borrow"):
        if due_date < loan_date:
            st.error("Due date cannot be before the loan date.")
        else:
            try:
                with conn.cursor() as cur:
                    cur.execute(
                        "INSERT INTO loans (book_id, member_id, loan_date, due_date) "
                        "VALUES (%s, %s, %s, %s) RETURNING loan_id",
                        (book[0], member[0], loan_date, due_date),
                    )
                    new_id = cur.fetchone()[0]
                conn.commit()
                st.session_state["borrow_msg"] = (
                    f"Loan {new_id} created: '{book[1]}' borrowed by {member[1]}."
                )
                st.rerun()
            except Exception as e:
                conn.rollback()
                st.error(f"Could not create the loan: {e}")
