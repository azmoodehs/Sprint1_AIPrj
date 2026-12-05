# Place Laurier — Sprint 1
AI tools were used to support brainstorming, code development, debugging and data analysis. AI-generated sections are marked. The student previously executed the notebook; the current notebook contains saved outputs for all 21 code cells, with no recorded execution errors.

## Reproduce
Install dependencies with `pip install -r requirements.txt`. Copy the seven supplied CSVs into `data/raw/` locally. Open `notebooks/eda_place_laurier.ipynb` and Run All. The executive summary is in `executive_summary.pdf`.

## Validation and privacy
Seven SQL queries were previously executed in Neon and headline metrics reconciled. Student-executed row-level reconciliation matched all 75,000 order IDs with no missing or extra orders. Ten of eleven compared columns matched directly (numeric absolute tolerance 1e-6). The ontime column had 5,827 Python False / SQL NULL differences; after normalizing SQL NULL to False for comparison only, all 825,000 compared values matched. This does not establish parity for untested columns; unknown delivery dates remain NULL in SQL. The SQL file in this repository is the Neon-tested revision. Run the temporary view and seven queries in the same PostgreSQL session. Statistical tests are exploratory; repeated customers and multiple comparisons limit inference. Never commit raw customer data or credentials.

## Optional dashboard (stretch)
Run `streamlit run app/dashboard.py` after configuring `.env` with `DATABASE_URL`. For Docker, run `docker build -t place-laurier-dashboard .` followed by `docker run --rm --env-file .env -p 8080:8080 place-laurier-dashboard` and open http://localhost:8080. The student reported successful local Streamlit and Docker server startup; all five charts have not been independently verified. Cloud deployment was not performed to avoid potential charges. The optional cloud deployment requirement is therefore incomplete. Never commit `.env`.
