# run_dbt_checks

**run_dbt_checks** is a Python CLI tool designed to run specified dbt checks on models within you project directory. It provides the ability to run all dbt CI tests or a specific test file, as well as customizable paths for the target dbt models.

## Features

- Executes a dbt parse to ensure all models configurations are updated.
- Collects all `.sql`, `.md`, and `.yml` files .
- Run dbt checks with option to execute models within a specific path.
- Runs dbt tests with option to execute all tests or a specific test file.
- Provides colored console output for better visibility of test results.
- Utilizes the `subprocess` module for running tests and parsing the dbt project.

## Installation

To install the package, from the root folder, run

   ```bash
   pip install .
   ```
However, this is done as part of the `make venv-setup` command

## Usage

Once installed, you can use the `run_dbt_checks` command from the `data/` directory in the command line.

### Running the Command

```bash
run_dbt_checks [OPTIONS]
```

### Options:

- **`-p, --dbt-models-path <path>`**  
  Specifies the path to search for dbt model files. Defaults to `dbt/models/analytics/marts/data`.

  ```bash
  run_dbt_checks --dbt-models-path /path/to/models
  ```

- **`-t, --test-file <file>`**  
  Specifies a specific test file to run. If provided, only this test will be executed.

  ```bash
  run_dbt_checks --test-file dbt_docs_test.py
  ```

### Example Commands:

1. **Run tests in the default path:**
   ```bash
   run_dbt_checks
   ```

2. **Run tests in a specific directory:**
   ```bash
   run_dbt_checks -p /path/to/models
   ```

3. **Run a specific test file:**
   ```bash
   run_dbt_checks -t dbt_schema_test.py
   ```

### How It Works

1. **Collecting Model Files:**  
   The tool traverses the specified directory to find all `.sql`, `.md`, and `.yml` files using the `get_all_files` function.

2. **Parsing the dbt Project:**  
   Before running any tests, it executes the `dbt parse` command to check for issues in the dbt project.

3. **Running Tests:**  
   It executes specified dbt test files on the collected model files using the `subprocess` module, capturing and displaying the results in colored output.
