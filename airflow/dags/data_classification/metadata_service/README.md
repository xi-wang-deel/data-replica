# Metadata Service

## Overview

The Metadata Service is responsible for managing and processing Snowflake table classifications using SDF (Snowflake Data Format) YAML files. It provides functionality to retrieve existing classifications from Snowflake and generate standardized classification files for data governance.

## Components

### 1. Source Classifier Retrieval (`get_source_classifiers.py`)

This component fetches existing classifier information from Snowflake and generates SDF YAML files.

#### Key Features:
- Multi-database support with concurrent processing
- Efficient classification data retrieval using combined queries
- Structured output generation with performance tracking
- Error handling and logging

#### Core Classes & Functions:
```python
# Example usage
from dbt.classification.get_source_classifiers import process_multiple_databases, load_database_configs

# Load configs and process databases
configs, settings = load_database_configs('metadata_service/config/database_config.yml')
results = process_multiple_databases(
    configs=configs,
    max_database_workers=settings['max_database_workers'],
    max_table_workers=settings['max_table_workers'],
    classification_dir=settings['classification_dir']
)
```

### 2. Classification Writer (`write_classifiers.py`)

Handles the parsing and writing of classification information into SDF YAML format.

#### Key Features:
- Efficient table classification collection structure
- Support for classifier-to-column indexing
- YAML file generation with consistent formatting
- Type-safe implementation with dataclasses

#### Core Classes:
```python
# Example usage
from metadata_service.write_classifiers import TableCollection, parse_multiple_sdf_yamls

# Parse multiple SDF YAML files
collection = parse_multiple_sdf_yamls([file_path1, file_path2])
```

### 3. Database Configuration (`database_config.yml`)

Configuration file that defines database processing settings and enabled databases.

## Directory Structure

      airflow/
      └── dags/
          └── classification/
              ├── config/
              │   ├── classification_configs.yml
              │   └── database_config.yml
              ├── ingestion_classifier_service/
              │   └── classify_raw_db.py
              ├── metadata_service/
              │   ├── utils/
              │   │   ├── logger_config.py
              │   │   └── shared_data_classes.py
              │   ├── get_source_classifiers.py
              │   └── write_classifiers.py
              └── models/
                  ├── base.py
                  ├── ingestion.py
                  └── metadata.py
      dbt/
      └── classification/
          └── classification_target/
              └── [generated sdf files]

## Configuration

### Database Config (`database_config.yml`):

```yaml
# Default configuration
classification_dir: "classification/target"

# Thread pool configuration
max_database_workers: 2  # Maximum concurrent database processing jobs
max_table_workers: 4     # Maximum concurrent table processing jobs per database

# Database configurations
databases:
  - name: RAW
    description: "Main raw data warehouse"
    enabled: true

  - name: SAND_ELIJAHE_RAW
    description: "Development sandbox"
    enabled: true

  - name: DEV_RAW
    description: "Development environment"
    enabled: false

# Logging configuration
logging:
  level: INFO
  format: "%(asctime)s - %(name)s - %(levelname)s - %(message)s"
  date_format: "%Y-%m-%d %H:%M:%S"
```

## Output Format

### SDF YAML Structure

```yaml
# example_table.sdf.yml
table:
  name: "database.schema.table_name"
  columns:
    - name: "column_1"
      classifiers:
        - "PRIVACY_CATEGORY.PII"
        - "SEMANTIC_CATEGORY.EMAIL"
    - name: "column_2"
      classifiers:
        - "PRIVACY_CATEGORY.PUBLIC"
        - "SEMANTIC_CATEGORY.ADDRESS"
```

## Usage

### Retrieving Source Classifiers

```python
from metadata_service.get_source_classifiers import load_database_configs, process_multiple_databases

# Load configuration
configs, settings = load_database_configs('metadata_service/config/database_config.yml')

# Process databases
results = process_multiple_databases(
    configs=configs,
    max_database_workers=settings['max_database_workers'],
    max_table_workers=settings['max_table_workers'],
    classification_dir=settings['classification_dir']
)
```

### Writing Classifiers

```python
from metadata_service.write_classifiers import parse_sdf_yaml, TableCollection

# Parse a single SDF file
table_info = parse_sdf_yaml('path/to/table.sdf.yml')

# Create a collection
collection = TableCollection()
collection.add_table(table_info)
```

## Performance Considerations

1. **Concurrent Processing**
   - Configurable number of worker threads for both database and table processing
   - Default settings: 2 database workers, 4 table workers per database
   - Adjust based on available resources and Snowflake warehouse size

2. **Memory Management**
   - Uses efficient data structures for classification storage
   - Minimal memory footprint for classification file generation

3. **Error Handling**
   - Graceful failure handling for individual tables
   - Continues processing despite individual failures
   - Comprehensive error logging and reporting

## Monitoring and Logging

The service uses a configured logger that provides:
- Standard logging format
- Configurable log levels
- Process tracking and timing information
- Error and warning notifications

## Best Practices

1. **Configuration Management**
   - Keep database configurations up to date
   - Regularly review enabled/disabled databases
   - Adjust worker counts based on performance metrics

2. **File Organization**
   - Maintain consistent directory structure
   - Use descriptive file naming
   - Regular cleanup of outdated classification files

3. **Performance Tuning**
   - Monitor execution times
   - Adjust worker counts based on system capabilities
   - Balance concurrent processing with resource usage

