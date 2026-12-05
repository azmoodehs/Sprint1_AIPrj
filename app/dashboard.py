# AI-generated — review and explain before submission
import os
from pathlib import Path
import pandas as pd
import psycopg
import streamlit as st
from dotenv import load_dotenv

load_dotenv()
st.set_page_config(page_title="Place Laurier | Due diligence", layout="wide")
st.title("Place Laurier — Investment committee")
@st.cache_data(ttl=600)
def load_metrics():
    url = os.getenv("DATABASE_URL") or st.secrets.get("DATABASE_URL")
    if not url:
        raise ValueError("Database configuration missing")
    sql = (Path(__file__).resolve().parents[1] / "sql/eda_queries.sql").read_text()
    view = sql.split("-- 1. Grain")[0]
    queries = {
        "Monthly GMV": "SELECT date_trunc('month',order_purchase_ts)::date AS month, sum(value) AS gmv FROM sprint1_order_fact WHERE order_status <> 'canceled' GROUP BY 1 ORDER BY 1",
        "Regional on-time rate": "SELECT region, 100*avg(ontime::int) AS pct FROM sprint1_order_fact WHERE order_status='delivered' AND days>=0 AND estimated_delivery_date IS NOT NULL GROUP BY 1 ORDER BY 2 DESC",
        "Repeat buyer GMV": "WITH c AS (SELECT customer_id,count(*) AS n,sum(value) AS gmv FROM sprint1_order_fact WHERE order_status <> 'canceled' GROUP BY 1) SELECT CASE WHEN n>=2 THEN 'Repeat' ELSE 'Single' END AS buyer,sum(gmv) AS gmv FROM c GROUP BY 1",
        "Approval delay": "SELECT order_status='canceled' AS canceled,avg(approval_hours) AS hours FROM sprint1_order_fact GROUP BY 1",
        "Review scores": "SELECT ontime,avg(score) AS stars FROM sprint1_order_fact WHERE order_status='delivered' AND days>=0 AND estimated_delivery_date IS NOT NULL AND score IS NOT NULL GROUP BY 1"
    }
    result = {}
    with psycopg.connect(url, connect_timeout=10) as conn:
        with conn.cursor() as cur:
            cur.execute(view)
            for title, query in queries.items():
                cur.execute(query)
                result[title] = pd.DataFrame(cur.fetchall(), columns=[c.name for c in cur.description])
    return result

try:
    metrics = load_metrics()
except Exception:
    st.error("Database unavailable. Check server-side DATABASE_URL and permissions.")
    st.stop()
st.caption("Aggregated data only • CAD • 2024–2025 • Observational analysis")
for title, df in metrics.items():
    st.subheader(title)
    df.iloc[:,1] = pd.to_numeric(df.iloc[:,1])
    if title == "Monthly GMV":
        st.line_chart(df, x=df.columns[0], y=df.columns[1])
    else:
        df[df.columns[0]] = df[df.columns[0]].astype(str)
        st.bar_chart(df, x=df.columns[0], y=df.columns[1])
st.caption("AI-assisted dashboard. Results are descriptive, not causal.")
