# SQL-YAML-Markdown Synchronization Tool

This tool maintains consistency between Snowflake SQL model files and their corresponding YAML metadata files and Markdown documentation files in a dbt/Looker project.

## Features

- **SQL Parsing**: Extracts column names from SELECT statements in the correct order
- **YAML Synchronization**: Updates YAML schema files with missing dimensions and correct order
- **Markdown Documentation**: Updates Markdown files with missing columns, inferred data types, and correct order
- **Smart Descriptions**: Generates descriptions for missing columns based on naming patterns
- **Data Type Inference**: Automatically infers data types based on column name patterns
- **Format Preservation**: Maintains proper formatting with blank lines between dimensions

## Usage

### Basic Usage

```bash
python sql_yaml_md_sync.py example_model.sql example_schema.yml example_documentation.md
```

### Advanced Usage

```bash
python sql_yaml_md_sync.py example_model.sql example_schema.yml example_documentation.md \
    --model-name my_model \
    --table-name my_table \
    --output-yaml updated_schema.yml \
    --output-md updated_docs.md \
    --dry-run
```

### Command Line Options

- `sql_file`: Path to SQL model file
- `yaml_file`: Path to YAML schema file  
- `md_file`: Path to Markdown documentation file
- `--model-name`: Model name for YAML (default: filename)
- `--table-name`: Table name for Markdown (default: filename)
- `--output-yaml`: Output file for updated YAML
- `--output-md`: Output file for updated Markdown
- `--dry-run`: Show output without writing files

## How It Works

1. **Parse SQL**: Extracts column names from the main SELECT statement, handling CTEs, aliases, and table prefixes
2. **Parse YAML**: Reads existing dimension definitions from the schema file
3. **Parse Markdown**: Reads existing column documentation from the markdown file
4. **Update YAML**: Adds missing dimensions with generated descriptions, maintains correct order
5. **Update Markdown**: Adds missing columns with inferred data types and descriptions, maintains correct order

## Column Name Patterns

The tool recognizes common naming patterns and generates appropriate descriptions and data types:

- `*_id` → VARCHAR, "Unique identifier for..."
- `*_date` → DATE, "Date when... occurred"
- `*_time` / `*_at` → TIMESTAMP, "Timestamp when... occurred"
- `*_amount` → DECIMAL, "Monetary amount for..."
- `*_count` → INTEGER, "Count of..."
- `*_flag` → BOOLEAN, "Boolean flag indicating..."
- `*_status` → VARCHAR, "Current status of..."
- `*_name` → VARCHAR, "Name of..."
- `*_email` → VARCHAR, "Email address for..."
- `*_url` → VARCHAR, "URL for..."

## Example

Given this SQL:

```sql
SELECT 
    user_id,
    email_address,
    first_name,
    created_at,
    total_amount,
    is_active
FROM users
```

The tool will:

1. **Update YAML** with all 6 columns in correct order, generating descriptions for missing ones
2. **Update Markdown** with all 6 columns, inferred data types, and descriptions

## Requirements

- Python 3.6+
- PyYAML

## Installation

```bash
pip install pyyaml
```

## Testing

Run the example files:

```bash
python sql_yaml_md_sync.py example_model.sql example_schema.yml example_documentation.md --dry-run
```

This will show you the updated YAML and Markdown content without writing files.
