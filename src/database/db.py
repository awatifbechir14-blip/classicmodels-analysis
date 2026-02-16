
import os
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker
from dotenv import load_dotenv
# Charger les variables 
load_dotenv()

DB_USER = os.getenv("DB_USER")
DB_PASS = os.getenv("DB_PASS")
DB_HOST = os.getenv("DB_HOST")
DB_PORT = os.getenv("DB_PORT")
DB_NAME = os.getenv("DB_NAME")

DATABASE_URL = (
    f"mysql+pymysql://{DB_USER}:{DB_PASS}"
    f"@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)

# POOL de connexions
engine = create_engine(
    DATABASE_URL,
    pool_size=5,
    max_overflow=10,
    pool_recycle=3600,
    pool_pre_ping=True
)

SessionLocal = sessionmaker(bind=engine)


# Fonction SELECT
def fetch_all(query, params=None):
    with engine.connect() as connection:
        result = connection.execute(text(query), params or {})
        return result.fetchall()


# Fonction INSERT / UPDATE / DELETE
def execute_query(query, params=None):
    with engine.connect() as connection:
        connection.execute(text(query), params or {})
        connection.commit()

