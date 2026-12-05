"""Verify a Neon connection without printing credentials or customer records."""
from pathlib import Path
import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv(Path(__file__).resolve().parents[1] / '.env')
url = os.getenv('DATABASE_URL')
if not url:
    raise SystemExit('Set DATABASE_URL in a local .env file (never commit credentials).')

engine = create_engine(url, pool_pre_ping=True)
with engine.connect() as conn:
    print('Database:', conn.execute(text('SELECT current_database()')).scalar_one())
    print('PostgreSQL version:', conn.execute(text('SHOW server_version')).scalar_one())
    print('Schema exists:', conn.execute(text("SELECT EXISTS (SELECT 1 FROM information_schema.schemata WHERE schema_name = 'laurier_raw')")).scalar_one())
    print('Tables:', conn.execute(text("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'laurier_raw' AND table_type = 'BASE TABLE'")).scalar_one())
