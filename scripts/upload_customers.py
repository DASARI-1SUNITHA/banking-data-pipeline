import os
import snowflake.connector

conn = snowflake.connector.connect(
    account="BHSLNPQ-OL77967",
    user="DASARI",
    password=os.environ["SNOWFLAKE_PASSWORD"],
    warehouse="COMPUTE_WH",
    database="DATA_ENGINEERING_DB",
    schema="RAW",
    role="ACCOUNTADMIN"
)

cursor = conn.cursor()

try:
    cursor.execute("""
        PUT file:///home/sunitha/banking-data-pipeline/data/raw/customers.csv
        @CUSTOMER_STAGE
        AUTO_COMPRESS=TRUE
        OVERWRITE=TRUE
    """)

    for row in cursor.fetchall():
        print(row)

finally:
    cursor.close()
    conn.close()
