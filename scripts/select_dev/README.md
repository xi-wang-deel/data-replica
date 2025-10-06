# Converting Snowflake Tables to Transient and Update Retention Period

A command-line utility to efficiently manage the data retention period for tables and schemas in Snowflake. This script
is primarily used for bulk-converting permanent tables to transient by setting their retention time.

---

## 📖 Overview

This script automates the process of updating data retention policies across multiple Snowflake schemas. It identifies
tables that do not match the desired retention period and generates the necessary DDL statements to modify them. The
modification for tables is performed using a safe, zero-downtime `CREATE-SWAP-DROP` pattern, ensuring data availability
throughout the operation.

---

## ✨ Features

- **Bulk Updates**: Modify multiple schemas and their tables in a single run.
- **Targeted Execution**: Automatically skips objects that already have the correct retention time set.
- **Zero-Downtime Table Changes**: Uses a `CREATE`, `SWAP`, and `DROP` strategy to change table properties without
  causing read/write interruptions.
- **Flexible Retention**: Set any retention period in days, with a default to 0 for converting to transient.
- **Dry Run Mode**: Validate the generated DDL statements by outputting them to a file before execution.
- **DEV Mode**: Execute commands on Snowflake data warehouses with a `DEV_` prefix.

---

## 🛠️ Prerequisites

Before running this script, ensure you have **the correct Snowflake Permissions**: <br>
The Snowflake role used to execute this script must have sufficient permissions in the target schemas, including:

* `USAGE` on the target database(s) and schema(s).
* `SELECT` access on the `INFORMATION_SCHEMA`.
* `SELECT` on the tables being altered.
* `CREATE TABLE` within the target schema(s).
* `ALTER TABLE` (specifically for the `SWAP` operation).
* `DROP TABLE`.
* The ability to `USE ROLE` of the table owner to perform these actions.

---

## 🚀 Usage Guide

The script is executed from the command line, specifying the schemas to modify and the desired retention period.

### Command Arguments

| Argument           | Description                                                                 | Required | Default               |
|--------------------|-----------------------------------------------------------------------------|:--------:|:---------------------:|
| `--schema-list`    | A space-separated list of fully-qualified schemas (`DATABASE.SCHEMA`).      |   Yes    |          N/A          |
| `--retention-days` | The target data retention time in days. Use `0` or `1` for transient.       |    No    |          `0`          |
| `--dry-run`        | Outputs the DDL statements to a file instead of executing them.             |    No    |         `False`       |
| `--output-file`    | File to write the DDL statements when using `--dry-run`.                    |    No    | `ddl_statements.sql`  |
| `--dev`            | Executes commands on `DEV_` prefixed Snowflake data warehouses.             |    No    |         `False`       |

---

### Examples

**Example 1: Convert all tables in a single schema to transient**

This command sets the data retention period to 0 days for all tables and the schema `MY_PROD_DB.FINANCE`.

```bash
python convert_permanent_to_transient.py --schema-list RAW.DEEL_CARDS
```

**Example 2: Set a 7-day retention for tables in multiple schemas**

This command sets the retention period to 7 days for tables and schemas in both RAW.DEEL_TIME_TRACKING and
RAW.DEEL_TREASURY_STREAM.

```Bash
python convert_permanent_to_transient.py \
  --schema-list RAW.DEEL_TIME_TRACKING RAW.DEEL_TREASURY_STREAM \
  --retention-days 7
 ```

## 🔬 How It Works

1. **Discovery**: The script first queries the `INFORMATION_SCHEMA` for each specified database to find all `BASE TABLE`
   objects
   within the target schemas that do not already have the desired `RETENTION_TIME`.

2. **DDL Generation (Tables)**: For each table identified, it generates a sequence of four DDL statements:
    - `USE ROLE {owner}`: Switches to the table owner's role to ensure permissions.
    - `CREATE OR REPLACE TRANSIENT TABLE ... COPY GRANTS`: Creates a new transient table with the desired properties,
      cloning
      the data and grants from the original.
    - `ALTER TABLE ... SWAP WITH ...`: Atomically swaps the new table with the original one. All incoming queries now
      hit
      the
      new table.
    - `DROP TABLE ...`: Drops the original table (which now has the temporary name).

3. **DDL Generation (Schemas)**: A simple `ALTER SCHEMA ... SET DATA_RETENTION_TIME_IN_DAYS = ...` statement is
   generated
   for each schema.

4. **Execution**: Finally, all generated DDL statements are sent to Snowflake for execution.

## 🤔 Troubleshooting

**Problem: "Permission denied" error during execution.**

- Solution: The role running the script lacks the necessary permissions in Snowflake. Refer to the Prerequisites section
  and ensure the role has all required privileges.

**Problem: The script runs but logs "No tables or schemas found that require changes."**

- Solution: This means all tables and schemas in the provided list already have the target retention period. The script
  is
  working as intended by skipping already-configured objects.

**Problem: ModuleNotFoundError: No module named 'orchestration'**

- Solution: The required internal utility orchestration.utils.snowflake_utils is not found. Make sure your project
  structure is correct and the module is accessible in your Python environment.

**Problem: Script skips a schema with a Skipping invalid schema format warning.**

- Solution: The script expects the format DATABASE.SCHEMA. Ensure your input for --schema-list follows this convention (
  e.g., MY_DB.PUBLIC not MY_DB.PUBLIC.MY_TABLE or just PUBLIC).







