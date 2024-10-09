# `run_dbt_checks`

**`run_dbt_checks`** is a Python CLI tool designed to streamline and automate checks on your dbt models. It offers flexible options for running dbt parsing, validating model files, and executing tests across your project. 

## Key Features

- **Automated `dbt parse`:** Ensures all model configurations are up-to-date.
- **File Collection:** Automatically finds `.sql`, `.md`, and `.yml` files in the specified path or in the default `dbt/models/` directory.
- **Selective Test Execution:** Run all tests, specific tests, or only tests for changed models.
- **Colored Output:** Uses colored text to enhance readability of results.
- **Git Integration:** Identifies changed models using Git commands for targeted testing.
  
## Installation

Make sure to set up the necessary Python environment and dependencies by running the following command from the project's root directory:

```bash
make venv-setup
```

If you encounter any issues during installation, reach out to the @data-platform team for support.

## Usage

After setting up, run the command from the project's root directory (`data/`):

```bash
run_dbt_checks [OPTIONS]
```

### Command-Line Options:

- **`-f, --dbt-filepath <path>`**  
  Specifies the path where dbt models are located. Defaults to `dbt/models/analytics/marts/data`.

  Example:
  ```bash
  run_dbt_checks --dbt-filepath /path/to/models
  ```

- **`-t, --test-file <file>`**  
  Specifies a specific test file to execute. Only the given test will be run.

  Example:
  ```bash
  run_dbt_checks --test-file dbt_test/dbt_docs_test.py
  ```

- **`-c, --changed-files`**  
  Runs tests only on dbt models that have changed according to Git. Automatically fetches the list of changed files.

  Example:
  ```bash
  run_dbt_checks --changed-files
  ```

- **`-l, --list-file <files>`**  
  Provide a custom list of files to treat as changed files for testing. This allows you to specify dbt models even if they have not been modified according to Git.

  Example:
  ```bash
  run_dbt_checks --list-file dbt/models/mymodel.sql dbt/models/othermodel.sql
  ```

- **`-p, --parse`**  
  Runs `dbt parse` before executing any tests to ensure the project's model configurations are valid.

  Example:
  ```bash
  run_dbt_checks --parse
  ```

- **`-s, --status <status>`**  
  Specifies which test types to run. Options include:
  - `all`: Runs all available tests (default).
  - `active`: Runs only active tests.
  - `disabled`: Runs disabled tests.
  - `test`: Runs tests marked as "test".

  Example:
  ```bash
  run_dbt_checks --status active
  ```

### Example Commands:

1. **Run all tests on the default dbt models path:**
   ```bash
   run_dbt_checks
   ```

2. **Run tests for a specific directory of dbt models:**
   ```bash
   run_dbt_checks --dbt-filepath dbt/models/analytics/marts/contracts
   ```

3. **Run only tests for models that have changed:**
   ```bash
   run_dbt_checks --changed-files
   ```

4. **Run tests on a specific test file:**
   ```bash
   run_dbt_checks --test-file dbt_test/dbt_schema_test.py
   ```

## Exit Codes

- **`0`**: All tests passed successfully.
- **`1`**: One or more tests failed.

Make sure to review the console output for details on any failed tests.
