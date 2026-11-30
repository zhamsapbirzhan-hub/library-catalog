import pandas as pd
import streamlit as st
import psycopg2

st.set_page_config(page_title="Fines", layout="wide")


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


st.title("Fines")

if "fine_msg" in st.session_state:
    st.success(st.session_state.pop("fine_msg"))

rows = fetch(
    """
    SELECT f.fine_id, b.title, m.full_name, f.amount, f.paid
    FROM fines f
    JOIN loans l ON l.loan_id = f.loan_id
    JOIN books b ON b.book_id = l.book_id
    JOIN members m ON m.member_id = l.member_id
    ORDER BY f.paid, f.fine_id DESC
    """
)
df = pd.DataFrame(
    rows, columns=["Fine ID", "Book", "Member", "Amount (tenge)", "Paid"]
)

only_unpaid = st.checkbox("Show unpaid only", value=True)
view = df[~df["Paid"]] if only_unpaid else df
st.write(f"Fines shown: {len(view)}")
st.dataframe(view, hide_index=True, use_container_width=True)

st.subheader("Mark a fine as paid")
unpaid = [r for r in rows if not r[4]]
if not unpaid:
    st.info("No unpaid fines.")
else:
    fine = st.selectbox(
        "Unpaid fine",
        unpaid,
        format_func=lambda r: f"Fine {r[0]}: {r[2]}, {r[1]} - {r[3]}",
    )
    if st.button("Mark as paid"):
        try:
            with conn.cursor() as cur:
                cur.execute(
                    "UPDATE fines SET paid = true WHERE fine_id = %s", (fine[0],)
                )
            conn.commit()
            st.session_state["fine_msg"] = f"Fine {fine[0]} marked as paid."
            st.rerun()
        except Exception as e:
            conn.rollback()
            st.error(f"Could not update the fine: {e}")
