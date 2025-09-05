from deel_custom_packages.utils.airflow_utils import is_prod

from deel_custom_packages.hooks.snowflake_estuary_persistence_hook import SnowflakeEstuaryPersistenceHook


# The environment parameter is a temporary fix to make it suitable to two different DAGS: PROD and DEMO, which
# are currently running in the same Airflow deployment, but ideally it should be handled by environment variables
def get_ingestion_config(environment: str = "PROD") -> list[dict]:
    """
    This function returns a list of objects containing the data ingestion configurations
    separated by source DB, all of these ingestinons are related to tables ingested by
    Estuary Flow and initially stored in the Snowflake Landing layer.

    Returns:
        dict:
            source_db (str): An alias for the source database of the target Estuary collections
            snowflake_landing_database (str): The name of the landing database to where the Estuary's data lands
            snowflake_raw_database (str): The name if the raw database to where Estuary's data will be moved
            snowflake_schema_pattern (str): The name of the schemas to be moved from landing to raw, must be in
                                            sql expressions like standard.
            snowflake_role (str): The name of the Snowflake role to be used to execute the Raw operations
            snowflake_warehouse (str): The name of the Snowflake warehouse to be used to execute the Raw opertions
            estuary_collection_prefix (str): The prefix of Estuary's collections to search for Primary key references
            estuary_materialization_prefix (str): The prefix of the Estuary's materilizations to search for DB reference
    """

    upper_environment: str = environment.upper()
    lower_environment: str = environment.lower()
    landing_database: str = f"{upper_environment}_LANDING" if upper_environment != 'PROD' else "LANDING"
    raw_database: str = f"{upper_environment}_RAW" if upper_environment != 'PROD' else "RAW"

    return [
        {
            "source_db": "deel",
            "snowflake_landing_database": landing_database,
            "snowflake_raw_database": raw_database,
            "snowflake_schema_pattern": "DEEL_%_STREAM",
            "snowflake_role": "ESTUARY_LOADER" if is_prod() else "DEVELOPER",
            "snowflake_warehouse": "WH_ESTUARY_LOADING" if is_prod() else "DEV",
            "estuary_collection_prefix": (
                "deel/prod/source/aurora_postegres/data/deel_db/"
                if upper_environment == 'PROD'
                else f"deel/{lower_environment}/source/aurora_postgres/data/deel_db/"
            ),
            "estuary_materialization_prefix": f"deel/{environment}/materialization/snowflake/landing/deel/",
            "default_parallelism": 30
        },
        {
            "source_db": "time_and_attendance",
            "snowflake_landing_database": landing_database,
            "snowflake_raw_database": raw_database,
            "snowflake_schema_pattern": "TIME_AND_ATTENDANCE_%_STREAM",
            "snowflake_role": "ESTUARY_LOADER" if is_prod() else "DEVELOPER",
            "snowflake_warehouse": "WH_ESTUARY_LOADING" if is_prod() else "DEV",
            "estuary_collection_prefix": (
                f"deel/{lower_environment}/source/aurora_postgres/data_platform/time_and_attendance/"
            ),
            "estuary_materialization_prefix": (
                f"deel/{lower_environment}/materialization/snowflake/landing/time_and_attendance/"
            ),
            "default_parallelism": 30
        },
        {
            "source_db": "compensation_management",
            "snowflake_landing_database": landing_database,
            "snowflake_raw_database": raw_database,
            "snowflake_schema_pattern": "COMPENSATION_MANAGEMENT_%_STREAM",
            "snowflake_role": "ESTUARY_LOADER" if is_prod() else "DEVELOPER",
            "snowflake_warehouse": "WH_ESTUARY_LOADING" if is_prod() else "DEV",
            "estuary_collection_prefix": (
                f"deel/{lower_environment}/source/aurora_postgres/data_platform/compensation_management/"
            ),
            "estuary_materialization_prefix": (
                f"deel/{lower_environment}/materialization/snowflake/landing/compensation_management/"
            ),
            "default_parallelism": 30
        },
        {
            "source_db": "wikijs",
            "snowflake_landing_database": landing_database,
            "snowflake_raw_database": raw_database,
            "snowflake_schema_pattern": "WIKIJS_%_STREAM",
            "snowflake_role": "ESTUARY_LOADER" if is_prod() else "DEVELOPER",
            "snowflake_warehouse": "WH_ESTUARY_LOADING" if is_prod() else "DEV",
            "estuary_collection_prefix": f"deel/{lower_environment}/source/aurora_postgres/data_platform/wikijs/",
            "estuary_materialization_prefix": f"deel/{lower_environment}/materialization/snowflake/landing/wikijs/",
            "default_parallelism": 30
        },
        {
            "source_db": "deel_it",
            "snowflake_landing_database": landing_database,
            "snowflake_raw_database": raw_database,
            "snowflake_schema_pattern": "DEELIT_%_STREAM",
            "snowflake_role": "ESTUARY_LOADER" if is_prod() else "DEVELOPER",
            "snowflake_warehouse": "WH_ESTUARY_LOADING" if is_prod() else "DEV",
            "estuary_collection_prefix": f"deel/{lower_environment}/source/aurora_postgres/data_platform/deel_it/",
            "estuary_materialization_prefix": f"deel/{lower_environment}/materialization/snowflake/landing/deel_it/",
            "default_parallelism": 30
        },
        {
            "source_db": "general_ledger",
            "snowflake_landing_database": landing_database,
            "snowflake_raw_database": raw_database,
            "snowflake_schema_pattern": "GENERAL_LEDGER_%_STREAM",
            "snowflake_role": "ESTUARY_LOADER" if is_prod() else "DEVELOPER",
            "snowflake_warehouse": "WH_ESTUARY_LOADING" if is_prod() else "DEV",
            "estuary_collection_prefix": (
                f"deel/{lower_environment}/source/aurora_postgres/data_platform/general_ledger/"
            ),
            "estuary_materialization_prefix": (
                f"deel/{lower_environment}/materialization/snowflake/landing/general_ledger/"
            ),
            "default_parallelism": 30
        },
        {
            "source_db": "mail_db",
            "snowflake_landing_database": landing_database,
            "snowflake_raw_database": raw_database,
            "snowflake_schema_pattern": "MAIL_DB_%_STREAM",
            "snowflake_role": "ESTUARY_LOADER" if is_prod() else "DEVELOPER",
            "snowflake_warehouse": "WH_ESTUARY_LOADING" if is_prod() else "DEV",
            "estuary_collection_prefix": f"deel/{lower_environment}/source/aurora_postgres/data_platform/mail_db/",
            "estuary_materialization_prefix": (
                f"deel/{lower_environment}/materialization/snowflake/landing/mail_db/"
            ),
            "default_parallelism": 30
        },
        {
            "source_db": "ddd_l2",
            "snowflake_landing_database": landing_database,
            "snowflake_raw_database": raw_database,
            "snowflake_schema_pattern": "DDD_L2_STREAM",
            "snowflake_role": "ESTUARY_LOADER" if is_prod() else "DEVELOPER",
            "snowflake_warehouse": "WH_ESTUARY_LOADING" if is_prod() else "DEV",
            "estuary_collection_prefix": f"deel/{lower_environment}/source/aurora_postgres/data/l2_replica/",
            "estuary_materialization_prefix": (
                f"deel/{lower_environment}/materialization/snowflake/landing/l2_replica/"
            ),
            "default_parallelism": 30
        }
    ]


def get_snowflake_persistence_hook(ingestion_config: dict) -> SnowflakeEstuaryPersistenceHook:
    """
    Returns Estuary's persistence hook instance

    Args:
        ingestion_config (dict): A dictionary containing the target ingestion configuration.

    Returns:
        SnowflakeEstuaryPersistenceHook: An instance of SnowflakeEstuaryPersistenceHook.
    """

    return SnowflakeEstuaryPersistenceHook(
        snowflake_landing_database=ingestion_config.get("snowflake_landing_database"),
        snowflake_raw_database=ingestion_config.get("snowflake_raw_database"),
        snowflake_role=ingestion_config.get("snowflake_role"),
        snowflake_warehouse=ingestion_config.get("snowflake_warehouse"),
        estuary_collection_prefix=ingestion_config.get("estuary_collection_prefix"),
        estuary_materialization_prefix=ingestion_config.get("estuary_materialization_prefix"),
        max_parallelism=ingestion_config.get("max_query_parallelism")
    )
