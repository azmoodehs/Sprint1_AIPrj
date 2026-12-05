# Place Laurier — Sprint 1
AI tools were used to support brainstorming, code development, debugging, and data analysis. The notebook was subsequently executed and tested by the student.

## Reproduce
Install Python and run `pip install -r requirements.txt`. Copy the seven supplied CSVs into `data/raw/` locally. From the repository root run `jupyter notebook` and open `notebooks/eda_place_laurier.ipynb`, then Run All. SQL examples are in `sql/eda_queries.sql`; Neon credentials are required to run them and were not available for verification.

## Privacy and limitations
Do not commit raw customer data (identifiers, city, language, postal information) or credentials. Only aggregated results are published. CSV execution succeeded. SQL fact-table parity, full audit reconciliation and all requested comparison tests have not been independently verified. No cloud deployment attempted.