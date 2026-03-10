import json
import logging
from datetime import datetime
from sqlalchemy import create_engine, Table, Column, Integer, String, Date, MetaData

logging.basicConfig(level=logging.INFO)

# QUESTION 2: Extract the data from the JSON file
def extract(file_path):
    with open(file_path) as f:
        return json.load(f)


# QUESTION 3: Transform the data
def transform(records):

    clean_rows = []

    for r in records:
        try:
            emp_id = int(r["id"])
            name = r["name"].strip()
            dept = r["department"].strip()
            salary = int(r["salary"])
            join_date = datetime.strptime(r["join_date"], "%Y-%m-%d").date()

            if salary <= 0:
                raise ValueError("Invalid salary")

            clean_rows.append({
                "id": emp_id,
                "name": name,
                "department": dept,
                "salary": salary,
                "join_date": join_date
            })

        except Exception as e:
            logging.warning(f"Skipping record {r}: {e}")

    return clean_rows


# QUESTION 4: Load data into SQL database
def load(rows, conn_string):

    engine = create_engine(conn_string)
    metadata = MetaData()
    # QUESTION 1: Create table "employees"
    employees = Table(
        "employees",
        metadata,
        Column("id", Integer, primary_key=True),
        Column("name", String(255)),
        Column("department", String(100)),
        Column("salary", Integer),
        Column("join_date", Date),
    )

    metadata.create_all(engine)

    with engine.begin() as conn:
        conn.execute(employees.insert(), rows)

    logging.info(f"Loaded {len(rows)} rows successfully")


# ---------------- MAIN ETL ----------------
def run_etl(json_file, conn_string):

    records = extract(json_file)
    clean_rows = transform(records)
    load(clean_rows, conn_string)


if __name__ == "__main__":

    conn_string = "sqlite:///company.db"

    run_etl("employees.json", conn_string)