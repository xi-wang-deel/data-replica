from datetime import datetime
import json
import yaml
from pathlib import Path
from typing import Union

from data_classification.utils.misc_utils import get_date_time_paths
from data_classification.utils.logger_config import get_logger
from data_classification.models.base import PerformanceMetrics
from data_classification.models.ingestion import ChangesData
from data_classification.ingestion_classification.services.snapshot_service import (
    SnapshotService,
    LocalFileBackend,
    S3Backend,
    SnapshotServiceError,
    get_s3_bucket
)
from data_classification.ingestion_classification.services.snowflake_service import (
    SnowflakeService,
    SnowflakeServiceError
)

# Instantiate logger
logger = get_logger(__name__)


def load_config():
    """Load classification configuration"""
    config_path = Path(__file__).parent / "config" / "classification_configs.yml"
    with open(config_path) as f:
        return yaml.safe_load(f)


def main():
    """
    Execute the automated classification workflow for RAW database tables and columns.

    This function orchestrates the end-to-end process of detecting schema changes and applying
    appropriate Snowflake classifications. The workflow consists of four main steps:

    1. Schema Snapshot Generation:
       - Creates a new snapshot of the current RAW database schema
       - Saves the snapshot to the configured storage backend (S3 or local filesystem)

    2. Change Detection:
       - Compares the new snapshot with the previous snapshot
       - Identifies new tables and new columns in existing tables
       - Generates a changes report detailing all detected modifications

    3. Classification Processing:
       - Applies Snowflake's SYSTEM$CLASSIFY function to new tables and columns
       - For new tables: Automatically applies classification tags
       - For existing tables: Generates and executes ALTER TABLE commands for new columns
       - Validates classification results against confidence thresholds

    4. Metrics and Results Storage:
       - Saves classification results for audit and tracking
       - Records performance metrics including execution times and success rates
       - Maintains execution logs and error reports

    The function uses the following components:
    - SnapshotService: Handles schema comparison and change detection
    - SnowflakeService: Manages database interactions and classification execution
    - Storage Backend: Either S3Backend or LocalFileBackend for persistent storage
    - PerformanceMetrics: Tracks execution statistics and timing

    Raises:
        SnowflakeServiceError: If there are issues with Snowflake operations
        SnapshotServiceError: If there are issues with snapshot processing
        Exception: For any other unexpected errors

    Output Files:
        - snapshot_YYYYMMDD.json: Current schema snapshot
        - detected_changes.metadata.json: Detailed change report
        - classification_results.metadata.json: Classification outcomes
        - performance_metrics.metadata.json: Execution statistics

    Note:
        The function uses configuration settings from classification_configs.yml
        for storage backend selection and file naming conventions.
    """
    # Load configuration
    config = load_config()

    # Get execution timestamp
    execution_time = datetime.now()
    date_path, time_path = get_date_time_paths(timestamp=execution_time)
    relative_path = f"{date_path.name}/{time_path.name}"

    # Initialize storage backend based on config. For dev purposes you can write to a local filesystem if desired
    if config['storage']['use_s3']:
        bucket_name = get_s3_bucket(config)
        if not bucket_name:
            raise ValueError("S3 enabled but no bucket configured for environment")

        storage = S3Backend(
            bucket_name=bucket_name,
            prefix=config['storage']['s3_prefix']
        )
    else:
        time_path.mkdir(parents=True, exist_ok=True)
        storage = LocalFileBackend(base_path=time_path)
        logger.info(f"Created new directory: {time_path}")

    # Initialize services
    snapshot_service = SnapshotService(
        storage_backend=storage,
        execution_timestamp=execution_time
    )
    snowflake_service = SnowflakeService()
    metrics = PerformanceMetrics(
        start_time=execution_time,
        total_duration=0.0,
        end_time=None,
        table_metrics={},
        successful_tables=0,
        failed_tables=0
    )

    try:
        # Generate new snapshot and save to storage
        current_snapshot = snowflake_service.get_raw_schema(timestamp=execution_time)
        snapshot_service.save_snapshot(current_snapshot, metrics)

        # Compare new snapshot to previous snapshot, and output diff as changes_data
        changes_data: ChangesData
        snapshot_path: Union[str, None]
        changes_data, snapshot_path = snapshot_service.process_changes(
            current_snapshot=current_snapshot,
            output_path=f"{relative_path}/{config['file_names']['changes']}"
        )

        # Generate and apply Snowflake classification for diffs in changes_data
        classification_results = snowflake_service.process_classifications(changes_data)

        # Save classification results json to storage, so we have historical logs
        storage.put_object(
            f"{relative_path}/{config['file_names']['results']}",
            json.dumps(classification_results, indent=2, default=str)
        )

        # Generate and save performance metrics to storage
        metrics.end_time = datetime.now()
        metrics.total_duration = (metrics.end_time - execution_time).total_seconds()

        metrics_data = {
            "timing": {
                "start_time": execution_time.isoformat(),
                "end_time": metrics.end_time.isoformat(),
                "total_duration_seconds": metrics.total_duration
            },
            "tables": {
                "successful": metrics.successful_tables,
                "failed": metrics.failed_tables
            },
            "table_metrics": metrics.table_metrics,
            "previous_snapshot": snapshot_path
        }

        storage.put_object(
            f"{relative_path}/{config['file_names']['metrics']}",
            json.dumps(metrics_data, indent=2, default=str)
        )

        logger.info(f"\nTest artifacts saved to: {relative_path}")

    except (SnowflakeServiceError, SnapshotServiceError) as e:
        logger.error(f"Error during processing: {str(e)}")
        raise
    except Exception as e:
        logger.error(f"Unexpected error: {str(e)}")
        raise
    finally:
        logger.info("\nTest complete")


if __name__ == "__main__":
    main()
