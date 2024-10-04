
# run_dbt_nodes

**run_dbt_nodes** is a CLI tool designed to help you run changed dbt models based on your Git diff. The tool provides flexibility to run models with upstream (parents) and downstream (children) dependencies and supports full-refresh operations.
For accurate results (to ensure it picks the corrrect changes), please merge master in to your branch before running the commmand.

## Features

- Automatically detect changed dbt models from your Git repository.
- Run the changed models with options to include parents and/or children dependencies.
- Supports flexible configuration for the depth of parent/child dependencies.
- Option to run a full-refresh on the selected models.
- Uses the dbt command with `--use-experimental-parser` and `--cache-selected-only` for optimized performance.

## Installation

To install the package, from the root folder, run

3. Install the package:
   ```bash
   pip install .
   ```
However, this is done as part of the `make venv-setup` command

## Usage

Once installed, you can use the `run_dbt_nodes` command from anywhere in your project directory.

### Running the Command

```bash
run_dbt_nodes [OPTIONS]
```

### Options:

- **`-fr, --full-refresh`**  
  Runs a full refresh of the models. Use this flag if you want to perform a complete rebuild of the models.
  
  ```bash
  run_dbt_nodes --full-refresh
  ```

- **`-cm, --command`**  
  The dbt command to be run, e.g build, test, run. Defaults to build.
  
  ```bash
  run_dbt_nodes --command test
  ```

- **`-ap, --all-parents`**  
  Runs all upstream dependencies (parents) of the changed models.

  ```bash
  run_dbt_nodes --all-parents
  ```

- **`-ac, --all-children`**  
  Runs all downstream dependencies (children) of the changed models.

  ```bash
  run_dbt_nodes --all-children
  ```

- **`-p, --parents <int>`**  
  Specifies the depth of parent dependencies to run. For example, `--parents 2` will run the models and two levels of upstream dependencies.

  ```bash
  run_dbt_nodes --parents 2
  ```

- **`-c, --children <int>`**  
  Specifies the depth of child dependencies to run. For example, `--children 2` will run the models and two levels of downstream dependencies.
  Defaults to 1 child to align with what we do in CI. 
  ```bash
  run_dbt_nodes --children 2
  ```
  If you need to just run the changes without the default 1 child, run with `--children 0`
  ```bash
  run_dbt_nodes --children 0
  ```

### Example Commands:
### Defaults
- runs dbt build command
- runs one child

1. **Run only the changed models:**
   ```bash
   run_dbt_nodes
   ```

2. **Test only the changed models:**
   ```bash
   run_dbt_nodes -c test
   ```

3. **Run changed models with full refresh:**
   ```bash
   run_dbt_nodes -fr
   ```

4. **Run changed models along with all their parents:**
   ```bash
   run_dbt_nodes -ap
   ```

5. **Run changed models with 2 levels of parents and 1 level of children:**
   ```bash
   run_dbt_nodes -p 2 -c 1
   ```

### How It Works

1. **Detecting Changed Models**:  
   The tool runs a Git command to identify all files that have been modified since the `master` branch. It includes models with `.sql`, `.yml`, or `.md` extensions located in the `dbt/` directory (excluding certain predefined files).

2. **Running dbt**:  
   The detected models are passed to the `dbt build` command with optional flags for full refresh, parent dependencies, and child dependencies. The command is optimized with the `--use-experimental-parser` and `--cache-selected-only` flags for faster execution.
