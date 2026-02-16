import os
from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.engine import Engine

load_dotenv()  # lit le fichier .env à la racine du projet

def get_engine() -> Engine:
    """
    Connexion MySQL sécurisée + pool de connexions.
    - Identifiants dans .env (pas dans le code)
    - Pool pour réutiliser les connexions
    """
    user = os.getenv("DB_USER")
    password = os.getenv("DB_PASS")
    host = os.getenv("DB_HOST", "127.0.0.1")
    port = os.getenv("DB_PORT", "3306")
    dbname = os.getenv("DB_NAME", "classicmodels")

    if not user or not password:
        raise ValueError("DB_USER ou DB_PASS manquant dans le fichier .env")

    url = f"mysql+pymysql://{user}:{password}@{host}:{port}/{dbname}?charset=utf8mb4"

    engine = create_engine(
        url,
        pool_size=5,
        max_overflow=10,
        pool_pre_ping=True,
        pool_recycle=3600
    )
    return engine

