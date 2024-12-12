import yaml
from typing import Dict, List, Optional
from collections import defaultdict
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed
from time import perf_counter
from datetime import datetime

from deel_custom_packages.utils.snowflake_utils import execute_query
from data_classification.models.metadata import (
    ColumnClassifications, ExecutionResult, PerformanceMetrics,
    DatabaseConfig, DatabaseResult
)
from data_classification.utils.logger_config import get_logger

# Logger Instance
logger = get_logger(__name__)


def load_database_configs(config_path: str | Path) -> tuple[List[DatabaseConfig], dict]:
    """Load database configurations from YAML file."""
    with open(config_path) as f:
        config = yaml.safe_load(f)

    settings = {
        'classification_dir': config.get('classification_dir', 'classification/classification_target'),
        'max_database_workers': config.get('max_database_workers', 2),
        'max_table_workers': config.get('max_table_workers', 4)
    }

    database_configs = [
        DatabaseConfig(name=db['name'])
        for db in config['databases']
        if db.get('enabled', True)
    ]

    return database_configs, settings


def get_combined_classification_query(databases: List[str]) -> str:
    """Generate a single classification query for multiple databases."""
    # Create the database filter condition
    database_filter = ', '.join(f"'{db.upper()}'" for db in databases)

    query = f"""
    with classifiers as (
        select
            concat(object_database,'.',object_schema,'.',object_name) as table_reference,
            object_database,
            object_schema,
            object_name,
            domain,
            column_id,
            column_name,
            max(iff(tag_name = 'PRIVACY_CATEGORY', tag_value, null)) as classifier_name,
            max(iff(tag_name = 'SEMANTIC_CATEGORY', tag_value, null)) as classifier_label_name
        from snowflake.account_usage.tag_references
        where
            object_database in ({database_filter})
            and tag_name != 'ANON_POLICY'
            and domain = 'COLUMN'
        group by all
    )

    select
        table_reference,
        column_name,
        lower(concat(classifier_name, '.', classifier_label_name)) as classifier
    from classifiers
    order by table_reference, column_name
    """
    return query


def process_query_results(results: List[dict]) -> Dict[str, Dict[str, ColumnClassifications]]:
    """Process query results into a structured format."""
    database_metadata = {}

    # Group results by database
    raw_data = defaultdict(lambda: defaultdict(lambda: defaultdict(set)))

    for row in results:
        table_ref = row['TABLE_REFERENCE'].strip().lower()
        database = table_ref.split('.')[0]
        column_name = row['COLUMN_NAME'].strip().lower()
        classifier = row['CLASSIFIER'].strip().upper() if row['CLASSIFIER'] else None

        if classifier:
            raw_data[database][table_ref][column_name].add(classifier)

    # Convert to immutable structure
    for database, tables in raw_data.items():
        database_metadata[database] = {
            table: ColumnClassifications({
                col: frozenset(classifiers)
                for col, classifiers in columns.items()
            })
            for table, columns in tables.items()
        }

    return database_metadata


def generate_raw_classification_structure(
        full_table_ref: str,
        columns: List[str],
        base_path: Path,
        classifiers: Dict[str, List[str]] = None
) -> Optional[str]:
    """Creates a classification file structure for a given Snowflake table reference."""
    try:
        parts = full_table_ref.strip().split('.')
        if len(parts) != 3:
            raise ValueError(f"Invalid table reference: {full_table_ref}")

        database, schema, table = [p.lower() for p in parts]
        dir_path = base_path / database / schema
        dir_path.mkdir(parents=True, exist_ok=True)
        file_path = dir_path / f"{table}.sdf.yml"
        classifiers = classifiers or {}

        yaml_content = {
            'table': {
                'name': f"{database}.{schema}.{table}",
                'columns': []
            }
        }

        for column_name in columns:
            column_entry = {'name': column_name}
            if column_name in classifiers and classifiers[column_name]:
                column_entry['classifiers'] = classifiers[column_name]
            yaml_content['table']['columns'].append(column_entry)

        with open(file_path, 'w') as f:
            yaml.dump(yaml_content, f, sort_keys=False, default_flow_style=False)

        return str(file_path)

    except Exception as e:
        logger.error(f"Error creating classification file: {str(e)}")
        return None


def process_database_metadata(
        database: str,
        metadata: Dict[str, ColumnClassifications],
        base_path: Path,
        max_workers: int
) -> DatabaseResult:
    """Process metadata for a single database."""
    start_time = datetime.now()
    start_perf = perf_counter()
    table_metrics = {}
    results = []

    with ThreadPoolExecutor(max_workers=max_workers) as executor:
        future_to_table = {
            executor.submit(
                generate_raw_classification_structure,
                full_table_ref=table_ref,
                columns=list(classifications.keys()),
                base_path=base_path,
                classifiers={
                    col: list(classifiers)
                    for col, classifiers in classifications.items()
                    if classifiers
                }
            ): table_ref
            for table_ref, classifications in metadata.items()
        }

        for future in as_completed(future_to_table):
            table_ref = future_to_table[future]
            table_start = perf_counter()
            try:
                file_path = future.result()
                processing_time = perf_counter() - table_start
                table_metrics[table_ref] = processing_time

                results.append(ExecutionResult(
                    table_ref=table_ref,
                    success=bool(file_path),
                    file_path=file_path,
                    error=None if file_path else "Failed to generate file",
                    processing_time=processing_time
                ))
            except Exception as e:
                processing_time = perf_counter() - table_start
                table_metrics[table_ref] = processing_time
                results.append(ExecutionResult(
                    table_ref=table_ref,
                    success=False,
                    file_path=None,
                    error=str(e),
                    processing_time=processing_time
                ))

    end_time = datetime.now()
    total_duration = perf_counter() - start_perf
    successful_tables = sum(1 for r in results if r.success)
    failed_tables = len(results) - successful_tables

    metrics = PerformanceMetrics(
        start_time=start_time,
        end_time=end_time,
        total_duration=total_duration,
        table_metrics=table_metrics,
        successful_tables=successful_tables,
        failed_tables=failed_tables
    )

    return DatabaseResult(
        database=database,
        execution_results=results,
        performance_metrics=metrics
    )


def process_multiple_databases(
        configs: List[DatabaseConfig],
        max_database_workers: int = 2,
        max_table_workers: int = 4,
        classification_dir: str = "classification/classification_target"
):
    """Process multiple databases with a single Snowflake connection."""
    start_time = datetime.now()
    logger.info(f"Starting multi-database processing at {start_time}")

    # Set up base path
    base_path = Path(classification_dir)
    base_path.mkdir(parents=True, exist_ok=True)

    # Get all database names
    database_names = [config.name for config in configs]

    try:
        # Execute single combined query in one Snowflake connection
        query = get_combined_classification_query(database_names)
        query_results = execute_query(
            query=query,
            returns_results=True,
            log="Successfully retrieved classification data for all databases"
        )

        # Process query results into structured metadata
        database_metadata = process_query_results(query_results)

        # Process each database's metadata concurrently
        results = []
        with ThreadPoolExecutor(max_workers=max_database_workers) as executor:
            future_to_db = {
                executor.submit(
                    process_database_metadata,
                    database=config.name,
                    metadata=database_metadata.get(config.name.lower(), {}),
                    base_path=base_path,
                    max_workers=max_table_workers
                ): config.name
                for config in configs
            }

            for future in as_completed(future_to_db):
                db_name = future_to_db[future]
                try:
                    result = future.result()
                    results.append(result)
                    logger.info(f"Completed processing database: {db_name}")
                except Exception as e:
                    logger.error(f"Failed to process database {db_name}: {str(e)}")

        end_time = datetime.now()
        duration = (end_time - start_time).total_seconds()

        # Log summary
        total_tables = sum(len(r.execution_results) for r in results)
        total_successful = sum(r.performance_metrics.successful_tables for r in results)
        total_failed = sum(r.performance_metrics.failed_tables for r in results)

        logger.info("\nOverall Processing Summary")
        logger.info(f"Total Duration: {duration:.2f} seconds")
        logger.info(f"Databases Processed: {len(results)}")
        logger.info(f"Total Tables Processed: {total_tables}")
        logger.info(f"Successful Tables: {total_successful}")
        logger.info(f"Failed Tables: {total_failed}")

        return

    except Exception as e:
        logger.error(f"Error in multi-database processing: {str(e)}")
        return []


if __name__ == "__main__":
    config_path = Path(__file__).parent.parent / "config" / "database_config.yml"
    configs, settings = load_database_configs(config_path)
    results = process_multiple_databases(
        configs=configs,
        max_database_workers=settings['max_database_workers'],
        max_table_workers=settings['max_table_workers'],
        classification_dir=settings['classification_dir']
    )
