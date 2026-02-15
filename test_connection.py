from sqlalchemy import text
from python_module.db_connection import get_engine

engine = get_engine()

with engine.connect() as connection:
    result = connection.execute(text("SELECT COUNT(*) FROM customers"))
    print("Nb customers =", result.scalar())


