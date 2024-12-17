import time
import logging
from typing import List
from orchestration.utils.snowflake_utils import execute_query


def get_schemas() -> List[str]:
    """Get list of all schemas from raw database"""
    query = """
        with spine as (
            select distinct table_schema
            from raw.information_schema.tables),
        joined as (
        select spine.table_schema, max(last_classified_on) as lco
        from spine
        left join snowflake.account_usage.data_classification_latest as dcl on spine.table_schema = dcl.schema_name
        group by 1)
        select table_schema
        from joined
        where lco < '2024-12-17'"""
    results = execute_query(query, returns_results=True)
    return [row['TABLE_SCHEMA'] for row in results]


def check_running_classifications() -> bool:
    """Check if any classification jobs are still running"""

    # Check for running classification jobs
    query = """
        SELECT COUNT(*) as COUNT
        FROM TABLE(SNOWFLAKE.INFORMATION_SCHEMA.QUERY_HISTORY())
        WHERE EXECUTION_STATUS = 'RUNNING'
        AND warehouse_name = 'CLASSIFICATION'
        AND START_TIME >= DATEADD(second, -60, CURRENT_TIMESTAMP())
    """
    result = execute_query(query, returns_results=True)
    return result[0]['COUNT'] > 1


def classify_schemas():
    """Main function to classify schemas sequentially"""
    try:
        # Get list of all schemas
        schemas = get_schemas()
        logging.info(f"Found {len(schemas)} schemas to classify")

        # Process each schema
        for schema in schemas:
            logging.info(f"\nProcessing schema: {schema}")

            # Switch to classification warehouse and role
            execute_query([
                "USE WAREHOUSE CLASSIFICATION",
                "USE ROLE SYSADMIN"
            ])

            # Start classification
            classify_query = f"""
                CALL SYSTEM$CLASSIFY_SCHEMA('RAW.{schema}',
                    {{'sample_count': 5000, 'auto_tag': true}})
            """
            execute_query(classify_query)
            logging.info(f"Started classification for {schema}")

            # Poll until completion
            while True:
                time.sleep(30)  # Wait 30 seconds between checks

                execute_query('USE WAREHOUSE DEV')
                if not check_running_classifications():
                    logging.info(f"Classification completed for {schema}")
                    break
                else:
                    logging.info(f"Classification still running for {schema}...")

    except Exception as e:
        logging.error(f"Error occurred: {str(e)}")
        raise


if __name__ == "__main__":
    classify_schemas()
