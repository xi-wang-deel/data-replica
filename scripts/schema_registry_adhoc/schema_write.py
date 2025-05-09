import os
import json
from datetime import datetime
import glob
import logging
import snowflake.connector

from orchestration.utils.snowflake_utils import snowflake_connection



def execute_query(
        query, params=None, returns_results: bool = False, log: str = "Query successfully executed"
):
    """
    Executes the given query/queries with optional parameters.
    If query is a str, the query will be executed and can return results.
    If the query is a list of strings, all the queries will be executed in one session and cannot return results.
    Returns a list of dictionaries if returns_results = True.

    Args:
        query: SQL query string or list of query strings
        params: Tuple or list of parameters for parameterized queries (optional)
        returns_results: If True, return query results as a list of dictionaries
        log: Log message to output on success
    """
    try:
        with snowflake_connection() as con:
            if isinstance(query, str):
                cursor = con.cursor()
                if params:
                    results = cursor.execute(query, params)
                else:
                    results = cursor.execute(query)
                if returns_results:
                    rows = results.fetchall()
                    # Get column names from the cursor description
                    column_names = [desc[0] for desc in results.description]
                    # Create a list of dictionaries
                    result_list = [dict(zip(column_names, row)) for row in rows]
                    return result_list

            elif isinstance(query, list):
                cursor = con.cursor()
                for idx, qry in enumerate(query):
                    cursor.execute(qry)
                    logging.info(f"executed query {idx + 1}/{len(query)} successfully")
            else:
                raise ValueError("query is neither a string or a list of strings")

            logging.info(log)

    except snowflake.connector.errors.ProgrammingError as e:
        error = f"An error occurred while executing the query: {e}"
        raise Exception(error)


def load_schemas_to_snowflake(schema_dir, dry_run=True):
    """
    Load schema JSON files from schema_registry into Snowflake table or simulate in dry run.

    Args:
        schema_dir (str): Path to schema_registry/customer_analytics_reporting directory
        dry_run (bool): If True, print data and queries instead of executing
    """
    # Define the target Snowflake table
    target_table = "dev_customer_analytics_reporting.ddd_admin.metadata"

    # Ensure the directory exists
    if not os.path.exists(schema_dir):
        raise FileNotFoundError(f"Directory {schema_dir} does not exist")

    # Find all JSON files in the schema_name/table_name.json structure
    json_files = glob.glob(os.path.join(schema_dir, "**", "*.json"), recursive=True)

    if not json_files:
        print("No JSON files found in the specified directory")
        return

    for json_file in json_files:
        try:
            # Read the JSON file
            with open(json_file, 'r') as f:
                schema_data = json.load(f)

            # Extract table_name from metadata
            table_name = schema_data.get('metadata', {}).get('table')
            if not table_name:
                # Fallback to file name if table is not specified
                table_name = os.path.splitext(os.path.basename(json_file))[0]

            # Extract columns and transform into a dictionary
            columns = schema_data.get('columns', [])
            column_metadata = {
                col['name']: {
                    'type': col.get('type'),
                    'nullable': col.get('nullable'),
                    'description': col.get('description', '').strip(),  # Strip whitespace
                    'allowed_values': col.get('allowed_values', []),
                    'is_pk': col.get('is_pk', False)
                } for col in columns
            }

            # Convert column_metadata to JSON string for Snowflake OBJECT
            column_metadata_json = json.dumps(column_metadata, ensure_ascii=False)

            # Validate JSON
            try:
                json.loads(column_metadata_json)
            except json.JSONDecodeError as e:
                raise ValueError(f"Invalid JSON generated for {json_file}: {str(e)}")

            # Version (not present in JSON, default to '1.0')
            version = '1.0'

            # Get current timestamp for created_at
            created_at = datetime.utcnow().strftime('%Y-%m-%d %H:%M:%S')

            # Construct the INSERT query with %s placeholders - handle JSON separately
            insert_query = """
                INSERT INTO dev_customer_analytics_reporting.ddd_admin.metadata (table_name, column_metadata, version, created_at)
                VALUES (
                    %s,
                    PARSE_JSON(%s),
                    %s,
                    %s
                )
            """

            # Parameters as a tuple
            params = (table_name, column_metadata_json, version, created_at)

            # Validate parameters
            if not all(isinstance(p, (str, type(None))) for p in params):
                raise ValueError(f"Invalid parameter types in {params} for file {json_file}")

            if dry_run:
                print(f"\nDry Run: Would process file {json_file}")
                print(f"Table Name: {table_name}")
                print(f"Version: {version}")
                print(f"Created At: {created_at}")
                print(f"Column Metadata: {json.dumps(column_metadata, indent=2)}")
                print(f"Raw JSON for PARSE_JSON: {column_metadata_json}")
                print(f"SQL Query: {insert_query.strip()}")
                print(f"Parameters: {params}")
            else:
                # Log query and parameters for debugging
                print(f"\nExecuting for file {json_file}")
                print(f"SQL Query: {insert_query.strip()}")
                print(f"Raw JSON for PARSE_JSON: {column_metadata_json}")
                print(f"Parameters: {params}")
                # Build the query with proper escaping for single quotes in JSON
                direct_insert_query = f"""
                    INSERT INTO dev_customer_analytics_reporting.ddd_admin.metadata (table_name, column_metadata, version, created_at)
                    SELECT 
                        '{table_name.replace("'", "''")}',
                        PARSE_JSON($${column_metadata_json}$$),
                        '{version.replace("'", "''")}',
                        '{created_at.replace("'", "''")}'
                """
                execute_query(direct_insert_query)
                print(f"Successfully loaded schema for table {table_name} from {json_file}")

        except Exception as e:
            print(f"Error processing {json_file}: {str(e)}")
            continue

def create_metadata_table(dry_run=True):
    """
    Create the metadata table in Snowflake if it doesn't exist or simulate in dry run.

    Args:
        dry_run (bool): If True, print the query instead of executing
    """
    create_table_query = """
        CREATE TABLE IF NOT EXISTS dev_customer_analytics_reporting.ddd_admin.metadata (
            table_name STRING,
            column_metadata OBJECT,
            version STRING,
            created_at TIMESTAMP_NTZ
        )
    """
    if dry_run:
        print("\nDry Run: Would create table with the following query:")
        print(create_table_query.strip())
    else:
        try:
            print("\nExecuting table creation query:")
            print(create_table_query.strip())
            execute_query(create_table_query)
            print("Metadata table created or already exists")
        except Exception as e:
            print(f"Error creating metadata table: {str(e)}")
            raise

if __name__ == "__main__":
    schema_registry_path = "/Users/elijah.evans/PycharmProjects/snowflake-analytics/schema_registry/customer_analytics_reporting"

    # Perform a dry run first to verify
    print("Starting dry run...")
    create_metadata_table(dry_run=False)
    load_schemas_to_snowflake(schema_registry_path, dry_run=False)
    print("\nDry run complete. No data was written to Snowflake.")