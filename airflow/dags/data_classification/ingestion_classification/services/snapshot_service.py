from datetime import datetime
import json
from typing import Dict, Optional, Set, List, Union
from pathlib import Path
from abc import ABC, abstractmethod

from deel_custom_packages.utils.aws_utils import S3Interface

from deel_custom_packages.utils.airflow_utils import is_prod
from data_classification.utils.logger_config import get_logger
from data_classification.models.base import PerformanceMetrics
from data_classification.models.ingestion import (
    TableChanges,
    TableChangeData,
    ChangesData,
    ColumnChange,
    SchemaSnapshot
)


def get_s3_bucket(config: dict) -> Optional[str]:
    """
    Get the appropriate S3 bucket based on environment and configuration.

    Args:
        config: Configuration dictionary containing s3_dev_bucket and s3_prod_bucket

    Returns:
        Optional[str]: The appropriate bucket name or None if S3 is not enabled
    """
    if not config.get('storage', {}).get('use_s3', False):
        return None

    return (
        config['storage']['s3_prod_bucket']
        if is_prod()
        else config['storage']['s3_dev_bucket']
    )


class StorageBackend(ABC):
    """Abstract base class for storage backends"""

    @abstractmethod
    def list_objects(self) -> list[dict]:
        """List objects in storage"""
        pass

    @abstractmethod
    def get_object(self, key: str) -> str:
        """Get object content as string"""
        pass

    @abstractmethod
    def put_object(self, key: str, content: str) -> None:
        """Put object content"""
        pass


class S3Backend(StorageBackend):
    """S3 storage backend implementation using deel AWS utils"""

    def __init__(self, bucket_name: str, prefix: str = "snowflake_snapshots/raw"):
        """
        Initialize S3 backend with bucket and specified prefix

        Args:
            bucket_name: Name of the S3 bucket
            prefix: Base prefix for all operations (default: snowflake_snapshots/raw)
        """
        self.s3_client = S3Interface(bucket_name=bucket_name)
        self.prefix = prefix.rstrip('/')  # Ensure no trailing slash
        self.logger = get_logger(__name__)

    def _get_full_key(self, key: str) -> str:
        """Ensure all keys are properly prefixed"""
        # Remove any leading slash
        key = key.lstrip('/')
        return f"{self.prefix}/{key}"

    def list_objects(self) -> List[dict]:
        """
        List snapshot objects using efficient prefix-based search
        """
        try:
            # Get all objects under the prefix
            all_objects = self.s3_client.get_keys_list(prefix=self.prefix)

            # Filter for snapshot files
            snapshot_objects = [
                obj for obj in all_objects
                if obj.endswith('.json') and 'snapshot_' in obj
            ]

            self.logger.info(f"Found {len(snapshot_objects)} snapshot files")

            # Process and sort snapshots
            files = []
            for obj_key in snapshot_objects:
                try:
                    metadata = self.s3_client.head_object(
                        bucket_name=self.s3_client.bucket_name,
                        key=obj_key
                    )

                    # Remove base prefix for consistency
                    relative_key = obj_key[len(f"{self.prefix}/"):] if obj_key.startswith(
                        f"{self.prefix}/") else obj_key

                    files.append({
                        'Key': relative_key,
                        'LastModified': metadata.get('LastModified')
                    })
                except Exception as e:
                    self.logger.warning(f"Error getting metadata for {obj_key}: {str(e)}")
                    continue

            # Sort by LastModified in descending order
            sorted_files = sorted(files, key=lambda x: x['LastModified'], reverse=True)
            self.logger.info(f"Successfully processed {len(sorted_files)} snapshots")

            return sorted_files

        except Exception as e:
            self.logger.error(f"Error listing snapshots: {str(e)}")
            return []

    def get_object(self, key: str) -> str:
        """
        Get object content as string

        Args:
            key: Object key relative to the base prefix

        Returns:
            str: Object content
        """
        try:
            full_key = self._get_full_key(key)
            self.logger.info(f"Getting object: {full_key}")

            # Split into folder path and filename
            folder = str(Path(full_key).parent)
            filename = Path(full_key).name

            self.logger.info(f"Reading from folder='{folder}', filename='{filename}'")

            content = self.s3_client.read(
                folder_name=folder,
                file_name=filename
            )
            return content.decode('utf-8') if isinstance(content, bytes) else content
        except Exception as e:
            error_msg = f"Failed to get object {key}: {str(e)}"
            self.logger.error(error_msg)
            raise

    def put_object(self, key: str, content: str) -> None:
        """
        Put object content

        Args:
            key: Object key relative to the base prefix
            content: Content to write
        """
        try:
            full_key = self._get_full_key(key)
            temp_path = Path(f"/tmp/{Path(key).name}")

            # Write content to temporary file
            with open(temp_path, 'w') as f:
                f.write(content)

            # Upload using the correct folder structure
            folder_path = str(Path(full_key).parent)
            file_name = Path(full_key).name

            self.s3_client.write(
                file_path=str(temp_path),
                key_folder=folder_path,
                s3_file_name=file_name,
                replace=True
            )

            # Clean up temporary file
            temp_path.unlink()
            self.logger.info(f"Successfully wrote object to {full_key}")
        except Exception as e:
            error_msg = f"Failed to put object {key}: {str(e)}"
            self.logger.error(error_msg)
            raise


class LocalFileBackend(StorageBackend):
    def __init__(self, base_path: str | Path):
        self.base_path = Path(base_path).parent.parent  # Go up to raw directory
        self.base_path.mkdir(parents=True, exist_ok=True)
        self.logger = get_logger(__name__)

    def list_objects(self) -> List[dict]:
        """
        List snapshot objects using recursive directory search
        """
        try:
            # Find all json files recursively
            all_files = list(self.base_path.rglob('*.json'))

            # Filter for snapshot files
            snapshot_files = [
                f for f in all_files
                if f.name.startswith('snapshot_') and f.name.endswith('.json')
            ]

            self.logger.info(f"Found {len(snapshot_files)} snapshot files")

            # Process and sort snapshots
            files = []
            for file_path in snapshot_files:
                try:
                    files.append({
                        'Key': str(file_path.relative_to(self.base_path)),
                        'LastModified': datetime.fromtimestamp(file_path.stat().st_mtime)
                    })
                    self.logger.info(f"Found snapshot file: {file_path}")
                except Exception as e:
                    self.logger.warning(f"Error processing file {file_path}: {str(e)}")
                    continue

            # Sort by LastModified in descending order
            sorted_files = sorted(files, key=lambda x: x['LastModified'], reverse=True)
            self.logger.info(f"Successfully processed {len(sorted_files)} snapshots")

            return sorted_files

        except Exception as e:
            self.logger.error(f"Error listing snapshots: {str(e)}")
            return []

    def get_object(self, key: str) -> str:
        file_path = self.base_path / key
        with open(file_path, 'r') as f:
            return f.read()

    def put_object(self, key: str, content: str) -> None:
        file_path = self.base_path / key
        file_path.parent.mkdir(parents=True, exist_ok=True)
        with open(file_path, 'w') as f:
            f.write(content)


class SnapshotServiceError(Exception):
    """Base exception for Snapshot service errors"""
    pass


class SnapshotService:
    def __init__(
            self,
            storage_backend: StorageBackend,
            execution_timestamp: Optional[datetime] = None,
            logger=None
    ):
        """
        Initialize SnapshotService with storage configuration

        Args:
            storage_backend: Storage backend implementation
            execution_timestamp: Timestamp to use for all file operations
            logger: Optional logger instance
        """
        self.storage = storage_backend
        self.execution_timestamp = execution_timestamp or datetime.now()
        self.logger = logger or get_logger(__name__)

    def _get_snapshot_key(self) -> str:
        """
        Generate key for a snapshot with new naming convention
        Should create: YYYYMMDD/HHMMSS/snapshot_YYYYMMDD.json
        """
        date_str = self.execution_timestamp.strftime('%Y%m%d')
        time_str = self.execution_timestamp.strftime('%H%M%S')
        return f"{date_str}/{time_str}/snapshot_{date_str}.json"

    def find_last_snapshot(self) -> tuple[SchemaSnapshot, str] | tuple[None, None]:
        """
        Retrieve the most recent previous schema snapshot from storage.

        This method:
        1. Lists all snapshot files from storage, sorted by LastModified timestamp
        2. Retrieves the second most recent snapshot (skipping the current one)
        3. Parses the snapshot JSON content into a SchemaSnapshot object

        Returns:
            tuple containing:
            - SchemaSnapshot: Parsed snapshot containing table and column information
            - str: Storage key/path of the snapshot file
            OR
            - (None, None): If no previous snapshots exist or if retrieval/parsing fails

        Note:
            Returns None if fewer than 2 snapshots exist, as comparison requires a
            previous snapshot distinct from the current one.

        Raises:
            Does not raise exceptions - errors are logged and returns None
        """
        try:
            # List all objects - no prefix needed anymore
            snapshots = self.storage.list_objects()

            if not snapshots:
                self.logger.info("No existing snapshots found")
                return None, None

            if len(snapshots) < 2:
                self.logger.info("Only one snapshot found (current), need at least two for comparison")
                return None, None

            # Get the second-latest snapshot (index 1 since they're sorted by LastModified)
            previous = snapshots[1]
            previous_key = previous['Key']

            try:
                snapshot_content = self.storage.get_object(previous_key)
                snapshot_data = json.loads(snapshot_content)

                # Convert to SchemaSnapshot
                return SchemaSnapshot(
                    timestamp=datetime.fromisoformat(snapshot_data['timestamp']),
                    tables={
                        table_ref: set(columns)
                        for table_ref, columns in snapshot_data['tables'].items()
                    }
                ), previous_key

            except Exception as e:
                self.logger.error(f"Error loading snapshot {previous_key}: {e}")
                return None, None

        except Exception as e:
            self.logger.error(f"Error finding last snapshot: {str(e)}")
            return None, None

    def save_snapshot(
            self,
            current_snapshot: SchemaSnapshot,
            metrics: PerformanceMetrics
    ) -> None:
        """
        Persist a schema snapshot to the configured storage backend.

        This method:
        1. Converts the SchemaSnapshot into a JSON-serializable format
        2. Generates a timestamped path using YYYYMMDD/HHMMSS directory structure
        3. Writes the snapshot to storage with consistent formatting
        4. Records execution time in the provided metrics

        The snapshot is saved with the format:
        - Path: YYYYMMDD/HHMMSS/snapshot_YYYYMMDD.json
        - Content: {
            'timestamp': 'YYYY-MM-DD HH:MM:SS',
            'tables': {
                'table_reference': ['column1', 'column2', ...]
            }
        }

        Args:
            current_snapshot: SchemaSnapshot containing the current database state
            metrics: PerformanceMetrics instance to track execution time

        Raises:
            SnapshotServiceError: If saving the snapshot fails for any reason
                (e.g., storage errors, serialization issues)
        """

        try:
            start_time = datetime.now()

            snapshot_data = {
                'timestamp': current_snapshot.timestamp.strftime('%Y-%m-%d %H:%M:%S'),
                'tables': {
                    table_ref: list(columns)
                    for table_ref, columns in current_snapshot.tables.items()
                }
            }

            key = self._get_snapshot_key()
            self.storage.put_object(
                key=key,
                content=json.dumps(snapshot_data, indent=2)
            )

            execution_time = (datetime.now() - start_time).total_seconds()
            metrics.table_metrics['snapshot_save'] = execution_time

            self.logger.info(f"Successfully saved snapshot to {key}")

        except Exception as e:
            error_msg = f"Failed to save snapshot: {str(e)}"
            self.logger.error(error_msg)
            raise SnapshotServiceError(error_msg) from e

    def compare_with_latest(self, current_snapshot: SchemaSnapshot) -> Dict[str, TableChanges]:
        """
            Compare the current database schema with the most recent previous snapshot to detect changes.

            This method identifies two types of changes:
            1. New tables: Tables present in current schema but not in previous snapshot
            2. Modified tables: Existing tables with new columns added

            For each change detected, creates a TableChanges object containing:
            - Table reference
            - Set of new columns
            - Modification metadata (timestamp, modified by)
            - Change type flag (new table vs modified table)

            The comparison process:
            1. Retrieves the previous snapshot using find_last_snapshot()
            2. If no previous snapshot exists, treats all current tables as new
            3. For existing tables, compares column sets to detect additions
            4. Records all changes in a mapping of table reference to TableChanges

            Args:
                current_snapshot: SchemaSnapshot containing the current database state

            Returns:
                Dict[str, TableChanges]: Mapping of table references to their detected changes.
                Empty dict if no changes found.

            Raises:
                SnapshotServiceError: If comparison fails due to data access or processing errors

            Example change detection:
                previous: table1 (col1, col2)
                current:  table1 (col1, col2, col3), table2 (col1)
                result:   {
                    'table1': TableChanges(new_columns={'col3'}, is_new_table=False),
                    'table2': TableChanges(new_columns={'col1'}, is_new_table=True)
                }
        """

        try:
            previous_snapshot, snapshot_path = self.find_last_snapshot()

            if not previous_snapshot:
                self.logger.info("No previous snapshot found, treating all as new")
                return self._process_all_as_new(current_snapshot)

            if not isinstance(previous_snapshot, SchemaSnapshot):
                self.logger.error(f"Invalid previous snapshot type: {type(previous_snapshot)}")
                return self._process_all_as_new(current_snapshot)

            if not hasattr(previous_snapshot, 'tables'):
                self.logger.error("Previous snapshot missing 'tables' attribute")
                return self._process_all_as_new(current_snapshot)

            changes: Dict[str, TableChanges] = {}

            # Compare current tables against previous snapshot
            for table_ref, current_columns in current_snapshot.tables.items():
                if table_ref not in previous_snapshot.tables:
                    # New table
                    changes[table_ref] = self._create_new_table_changes(
                        table_ref,
                        current_columns
                    )
                else:
                    # Check for new columns in existing table
                    new_columns = current_columns - previous_snapshot.tables[table_ref]
                    if new_columns:
                        changes[table_ref] = self._create_column_changes(
                            table_ref,
                            new_columns
                        )

            if changes:
                self.logger.info(
                    f"Found changes in {len(changes)} tables: "
                    f"{', '.join(changes.keys())}"
                )
            else:
                self.logger.info("No changes detected")

            return changes

        except Exception as e:
            error_msg = f"Failed to compare snapshots: {str(e)}"
            self.logger.error(error_msg)
            raise SnapshotServiceError(error_msg) from e

    def _process_all_as_new(self, snapshot: SchemaSnapshot) -> Dict[str, TableChanges]:
        """
            Convert all tables and columns in a snapshot to TableChanges marked as new.

            Used as a fallback when:
            1. No previous snapshot exists for comparison
            2. Previous snapshot is invalid or corrupted
            3. Previous snapshot type validation fails

            Creates a TableChanges object for each table in the snapshot with:
            - All columns marked as new
            - is_new_table flag set to True
            - Modified timestamp set to current time
            - Modified by set to "SYSTEM"

            Args:
                snapshot: SchemaSnapshot containing tables to process

            Returns:
                Dict[str, TableChanges]: Mapping of table references to their TableChanges,
                where each table is treated as a new addition with all columns marked as new.

            Example:
                Input snapshot:
                    table1: {col1, col2}
                    table2: {col3}
                Returns:
                    {
                        'table1': TableChanges(
                            new_columns={col1, col2},
                            is_new_table=True,
                            modified_by="SYSTEM"
                        ),
                        'table2': TableChanges(
                            new_columns={col3},
                            is_new_table=True,
                            modified_by="SYSTEM"
                        )
                    }
            """
        return {
            table_ref: self._create_new_table_changes(table_ref, columns)
            for table_ref, columns in snapshot.tables.items()
        }

    @staticmethod
    def _create_new_table_changes(
            table_ref: str,
            columns: Set[str]
    ) -> TableChanges:
        """
        Create TableChanges object for a new table

        Args:
            table_ref: Table reference
            columns: Set of column names

        Returns:
            TableChanges: Changes object marked as new table
        """
        return TableChanges(
            table_reference=table_ref,
            new_columns=columns,
            modified_columns={
                col: ColumnChange(
                    name=col,
                    is_new=True
                )
                for col in columns
            },
            last_modified=datetime.now(),
            modified_by="SYSTEM",
            is_new_table=True
        )

    @staticmethod
    def _create_column_changes(
            table_ref: str,
            new_columns: Set[str]
    ) -> TableChanges:
        """
        Create TableChanges object for new columns in existing table

        Args:
            table_ref: Table reference
            new_columns: Set of new column names

        Returns:
            TableChanges: Changes object marked as column modifications
        """
        return TableChanges(
            table_reference=table_ref,
            new_columns=new_columns,
            modified_columns={
                col: ColumnChange(
                    name=col,
                    is_new=True
                )
                for col in new_columns
            },
            last_modified=datetime.now(),
            modified_by="SYSTEM",
            is_new_table=False
        )

    def process_changes(
            self,
            current_snapshot: SchemaSnapshot,
            output_path: Union[str, Path, None] = None
    ) -> tuple[ChangesData, Union[str, None]]:
        """
        Process schema changes and generate a formatted change report.

        This method serves as the main orchestrator for change detection by:
        1. Finding the previous snapshot for comparison
        2. Detecting schema changes (new tables and columns)
        3. Generating a structured changes report
        4. Saving the report to storage if output_path provided
        5. Tracking summary statistics of changes

        The ChangesData report structure:
        {
            "timestamp": "ISO format timestamp",
            "previous_snapshot": "path/to/previous/snapshot.json",
            "changes": {
                "table_ref": {
                    "new_columns": ["col1", "col2"],
                    "modified_by": "SYSTEM",
                    "last_modified": "ISO format timestamp",
                    "is_new_table": true/false
                }
            },
            "summary": {
                "new_tables": count,
                "modified_tables": count,
                "total_new_columns": count
            }
        }

        Args:
            current_snapshot: SchemaSnapshot containing current database state
            output_path: Optional path/key where the changes report should be saved.
                        If None, report is only returned, not saved.

        Returns:
            tuple containing:
            - ChangesData: Structured report of all detected changes
            - str or None: Path to previous snapshot used for comparison,
                          None if no previous snapshot exists

        Raises:
            SnapshotServiceError: If change processing fails due to:
                - Storage access errors
                - JSON serialization errors
                - Invalid snapshot data
        """
        try:
            previous_snapshot, snapshot_path = self.find_last_snapshot()

            changes_data: ChangesData = {
                "timestamp": datetime.now().isoformat(),
                "previous_snapshot": snapshot_path,
                "changes": {},
                "summary": {
                    "new_tables": 0,
                    "modified_tables": 0,
                    "total_new_columns": 0
                }
            }

            if not previous_snapshot:
                self.logger.info("No previous snapshot found - treating all as new")
                if output_path:
                    self.storage.put_object(
                        str(output_path),
                        json.dumps(changes_data, indent=2, default=str)
                    )
                return changes_data, None

            changes = self.compare_with_latest(current_snapshot)

            if changes:
                for table_ref, table_changes in changes.items():
                    table_data: TableChangeData = {
                        "new_columns": sorted(list(table_changes.new_columns)),
                        "modified_by": table_changes.modified_by,
                        "last_modified": table_changes.last_modified.isoformat(),
                        "is_new_table": table_changes.is_new_table
                    }
                    changes_data["changes"][table_ref] = table_data

                    # Update summary statistics
                    if table_changes.is_new_table:
                        changes_data["summary"]["new_tables"] += 1
                    else:
                        changes_data["summary"]["modified_tables"] += 1
                    changes_data["summary"]["total_new_columns"] += len(table_changes.new_columns)

                # Log summary of changes
                self.logger.info("\nChange Summary:")
                self.logger.info(f"New Tables: {changes_data['summary']['new_tables']}")
                self.logger.info(f"Modified Tables: {changes_data['summary']['modified_tables']}")
                self.logger.info(f"Total New Columns: {changes_data['summary']['total_new_columns']}")
            else:
                self.logger.info("No changes detected")

            # Save changes data if output path is provided
            if output_path:
                self.storage.put_object(
                    str(output_path),
                    json.dumps(changes_data, indent=2, default=str)
                )

            return changes_data, snapshot_path

        except Exception as e:
            error_msg = f"Failed to process changes: {str(e)}"
            self.logger.error(error_msg)
            raise SnapshotServiceError(error_msg) from e
