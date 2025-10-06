# Snowflake Classification Engine

## Overview

The Snowflake Classification Engine is an automated system that detects schema changes in Snowflake databases and applies appropriate data classifications. It runs every 15 minutes, monitoring for new tables and columns, and automatically applies privacy and semantic classifications using Snowflake's SYSTEM$CLASSIFY function.

## Key Features

- Automated schema change detection
- Privacy and semantic classification using Snowflake's native capabilities
- Support for both S3 and local file storage backends
- Concurrent processing of multiple databases and tables
- Comprehensive logging and metrics collection
- Error handling and recovery mechanisms

## Architecture

### Core Components

1. **SnowflakeService** (`snowflake_service.py`)
   - Handles all interactions with Snowflake
   - Executes SYSTEM$CLASSIFY operations
   - Manages classification tag application
   - Supports concurrent table processing

2. **SnapshotService** (`snapshot_service.py`)
   - Manages schema snapshots
   - Detects schema changes
   - Supports multiple storage backends (S3/Local)
   - Handles snapshot comparison and diff generation

3. **Main Orchestrator** (`main.py`)
   - Coordinates the overall classification workflow
   - Manages service lifecycle
   - Handles error conditions
   - Collects and stores metrics

### Storage Structure

```
bucket_root_folder/
└── snowflake_snapshots/
    └── raw/
        └── YYYYMMDD/
            └── HHMMSS/
                ├── snapshot_YYYYMMDD.json
                ├── detected_changes.metadata.json
                └── performance_metrics.metadata.json
```

## Configuration

### Required Configuration Files

1. `classification_configs.yml`:
   ```yaml
   storage:
     use_s3: true
     s3_bucket: "your-bucket-name"
     s3_prefix: "snowflake_snapshots/raw"

   file_names:
     snapshot: "snapshot.json"
     changes: "detected_changes.metadata.json"
     results: "classification_results.metadata.json"
     metrics: "performance_metrics.metadata.json"
   ```

2. Database configuration:
   ```yaml
   databases:
     - name: RAW
       description: "Main raw data warehouse"
       enabled: true
   ```

## Workflow

1. **Schema Snapshot Generation**
   - Creates new snapshot of current RAW database schema
   - Saves snapshot to configured storage backend

2. **Change Detection**
   - Compares new snapshot with previous version
   - Identifies new tables and columns
   - Generates changes report

3. **Classification Processing**
   - Applies SYSTEM$CLASSIFY to changed elements
   - Auto-tags new tables
   - Generates ALTER TABLE commands for new columns
   - Validates classification results

4. **Results Storage**
   - Saves classification results
   - Records performance metrics
   - Maintains execution logs

## Usage

### Running the Engine

```python
from dbt.classification.ingestion_classification.main import main

if __name__ == "__main__":
    main()
```

### Integration with Airflow

The engine can be integrated into Airflow DAGs:

```python
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.dags.classification.ingestion_classification.main import main

dag = DAG(
    'classification_engine',
    schedule_interval='*/15 * * * *',  # Every 15 minutes
    # ... other DAG parameters
)

classify_task = PythonOperator(
    task_id='run_classification',
    python_callable=main,
    dag=dag
)
```

## Error Handling

The engine implements comprehensive error handling:

- Schema snapshot failures
- Classification execution errors
- Storage backend issues
- Concurrent processing errors

Errors are logged and stored in the appropriate storage location with full context and stack traces.

## Monitoring and Metrics

The engine collects various performance metrics:

- Execution time per table
- Success/failure rates
- Classification confidence scores
- Total tables and columns processed

Metrics are stored in `performance_metrics.metadata.json` for each run.

## Best Practices

1. **Storage Management**
   - Implement retention policies for snapshots
   - Regular cleanup of old metadata files
   - Monitor storage usage

2. **Performance Optimization**
   - Adjust concurrent processing parameters based on warehouse size
   - Monitor execution times and adjust sampling sizes
   - Use appropriate warehouse sizing

3. **Monitoring**
   - Set up alerts for failed classifications
   - Monitor classification confidence scores
   - Track storage usage and cleanup old snapshots

## Troubleshooting

Common issues and solutions:

1. **Missing Classifications**
   - Check sampling size configuration
   - Verify column data quality
   - Review confidence score thresholds

2. **Performance Issues**
   - Adjust concurrent processing parameters
   - Check warehouse sizing
   - Review table sampling configuration

3. **Storage Issues**
   - Verify storage backend configuration
   - Check permissions
   - Monitor storage quotas

