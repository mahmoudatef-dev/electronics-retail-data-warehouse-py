import os 
from pathlib import Path
from dotenv import load_dotenv 
from sqlalchemy.engine import URL 
from sqlalchemy import create_engine , text


PROJECT_ROOT = Path(__file__).resolve().parent

load_dotenv( PROJECT_ROOT / ".env" )

REQUIRED_VARS = ["DB_HOST", "DB_PORT", "DB_NAME", "DB_USER", "DB_PASSWORD" ]

def get_engine() :

    missing_vars = [name for name in REQUIRED_VARS if not os.getenv(name)]

    if missing_vars:

        raise RuntimeError(f"Missing Required Environment Variables : {', '.join(missing_vars)}")


    url = URL.create(

        "postgresql+psycopg2" , 
        host = os.getenv("DB_HOST") ,
        port = int(os.getenv("DB_PORT")) ,
        database = os.getenv("DB_NAME") ,
        username = os.getenv("DB_USER") , 
        password = os.getenv("DB_PASSWORD") ,
        
    )

    return create_engine(url)


def check_connection():

    engine = get_engine()

    with engine.connect() as conn:
        return conn.execute(text("SELECT VERSION()")).scalar_one()

if __name__ == "__main__" :

    print(f"Connected to Database : {check_connection()}")
