# Place Laurier — Sprint 1
AI tools were used to support brainstorming, code development, debugging, and data analysis. The notebook was subsequently executed and tested by the student.

## Reproduce the CSV analysis
Install Python and run `pip install -r requirements.txt`. Copy the seven supplied CSVs into `data/raw/` locally. From the repository root run `jupyter notebook` and open `notebooks/eda_place_laurier.ipynb`, then Run All.

## Neon PostgreSQL setup
Neon project: `Place-Laurier`; organization: `org-odd-cloud-52050255`; database: `place_laurier`; branch: `main`. The `laurier_raw` schema has been created. All seven raw CSV tables were imported successfully (338,148 rows reported by the import script).

For local development, copy `.env.example` to `.env` and replace the placeholder `DATABASE_URL` with the pooled connection string copied from Neon Console > Connect (select the `place_laurier` database). Keep `.env` private; it is ignored by Git. Then run:

```bash
python sql/check_neon_connection.py
```

The SQL queries in `sql/eda_queries.sql` require the seven CSV datasets to be imported as tables under `laurier_raw` first. The temporary fact view and all seven queries were executed successfully in one Neon transaction. Headline results: 75,000 unique orders, CAD 18,357,479.30 GMV, CAD 253.61 AOV, and 799 exact duplicate source rows. Headline metrics agree with the previously reported notebook results.

## Privacy and limitations
Do not commit raw customer data (identifiers, city, language, postal information) or credentials. Only aggregated results are published. CSV execution succeeded. Full row-level SQL/Python parity, payment tie handling, and all requested comparison tests have not been independently verified. The Neon database is provisioned and populated.
