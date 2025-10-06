from deel_custom_packages.utils.snowflake_utils import create_table, bulk_insert
import os


def insert_table_ingestion_logs(values):
    """
    Function to create `table_ingestion_log` table and perform a bulk insert operations.
    """
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    schema = "data_observability"
    table_name = "table_ingestion_log"
    table_ingestion_log_cols = {
        "id": "INTEGER IDENTITY PRIMARY KEY",
        "operation": "VARCHAR",
        "table_source": "VARCHAR",
        "schema_name": "VARCHAR",
        "table_name": "VARCHAR",
        "created_by": "VARCHAR",
        "created_at": "TIMESTAMP_TZ",
    }

    # Create the table
    create_table(
        db=raw_db,
        schema=schema,
        table_name=table_name,
        cols_dict=table_ingestion_log_cols
    )

    # Prepare the SQL statement for bulk insert
    columns = ', '.join([col for col in table_ingestion_log_cols.keys() if col != "id"])
    placeholders = ', '.join(['%s'] * (len(table_ingestion_log_cols) - 1))
    sql = f"""
        INSERT INTO {raw_db}.{schema}.{table_name} ({columns})
        VALUES ({placeholders})
    """
    print(sql)

    # Perform the bulk insert operation
    bulk_insert(sql=sql, values=values)
