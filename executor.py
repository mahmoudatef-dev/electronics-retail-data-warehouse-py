from database import PROJECT_ROOT , get_engine 


def run_sql_file(path) :

    path = PROJECT_ROOT / path

    sql = path.read_text( encoding = "utf-8" )

    engine = get_engine()
    conn = engine.raw_connection()

    try : 
        with conn.cursor() as cur : 
            cur.execute(sql)
        conn.commit()
        print(f"Executed SQL from {path.name} successfully.")

    except Exception : 
        conn.rollback()
        raise 

    finally :
        conn.close()

if __name__ == "__main__" :

    import sys

    run_sql_file(sys.argv[1])