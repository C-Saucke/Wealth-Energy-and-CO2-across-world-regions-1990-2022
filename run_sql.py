"""
Runs a .sql file against semester_project.db.
Usage: python run_sql.py SQL_Tables.sql
"""
import sqlite3
import sys
from pathlib import Path

import pandas as pd

folder = Path(__file__).parent
script = (folder / sys.argv[1]).read_text(encoding="utf-8")
connection = sqlite3.connect(folder / "semester_project.db")

statement = ""
for line in script.splitlines(keepends=True):
    if line.strip().startswith("--"):
        continue
    statement += line
    if sqlite3.complete_statement(statement):
        sql = statement.strip()
        if sql.upper().startswith("SELECT"):
            print(pd.read_sql_query(sql, connection).to_string(index=False), "\n")
        else:
            connection.execute(sql)
        statement = ""

connection.commit()
connection.close()
print("Done:", sys.argv[1])
