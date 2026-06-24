import os
from pathlib import Path

from sqlalchemy import create_engine


DATA_DIR = Path(__file__).resolve().parents[1] / "data"
TARGET_SCHEMA = "Extract"

CONNECTION_STRING = (
     "mssql+pyodbc://grupa-e:kochamPIWO123@grupa-e.database.windows.net/grupa-e-sql-server"
     "?driver=ODBC+Driver+18+for+SQL+Server&TrustServerCertificate=yes"
 )



def get_engine():
    if not CONNECTION_STRING:
        raise RuntimeError(
            "Set MINI_PROJEKT_CONNECTION_STRING env var or uncomment CONNECTION_STRING in _db.py"
        )
    return create_engine(CONNECTION_STRING)
