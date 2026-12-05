# Place Laurier — Sprint 1
AI tools were used to support brainstorming, code development, debugging and data analysis. AI-generated sections are marked. The student previously executed the notebook; the current notebook contains saved outputs for all 21 code cells, with no recorded execution errors.

## Reproduce
Install dependencies with `pip install -r requirements.txt`. Copy the seven supplied CSVs into `data/raw/` locally. Open `notebooks/eda_place_laurier.ipynb` and Run All. The executive summary is in `executive_summary.pdf`.

## Validation and privacy
Seven SQL queries were previously executed in Neon and headline metrics reconciled. Full row-level parity is unverified. The SQL file in this repository is the Neon-tested revision. Run the temporary view and seven queries in the same PostgreSQL session. Statistical tests are exploratory; repeated customers and multiple comparisons limit inference. Never commit raw customer data or credentials.
