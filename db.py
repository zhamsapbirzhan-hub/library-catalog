import psycopg2
import streamlit as st


@st.cache_resource
def _connect():
    return psycopg2.connect(**st.secrets["postgres"])


def get_connection():
    """Return a working connection. If the cached one was closed
    (the database restarted or went to sleep), open a new one."""
    conn = _connect()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT 1")
        conn.rollback()
    except (psycopg2.OperationalError, psycopg2.InterfaceError):
        _connect.clear()
        conn = _connect()
    return conn
