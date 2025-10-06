# run_dbt_checks

**`run_dbt_checks`** is a Python CLI tool designed to streamline and automate checks on your dbt models. It offers
flexible options for running dbt parsing, validating model files, and executing tests across your project. This document
provides details on key functionality and the various flags/options available to users. Additionally, it includes
example usage, output, and information on where this tool has been implemented throughout the project.

Demo Video
🎦: [run_dbt_checks Demo Video](https://drive.google.com/file/d/1lggAcO6hx75IXCXDCDlnrw-xjr6c51la/view?usp=sharing)

## Key Features

- **Dynamic Target Selection:** Supports flexible processes to target specific files.
    - **File Collection:** Automatically locates `.sql`, `.md`, and `.yml` files within a designated path or from a
      given list.
    - **Git Integration:** Detects modified models using Git commands for more focused testing.
- **dbt Check Configuration:** Centralizes management of dbt Check execution and severity settings.
- **Selective Execution:** Allows running all checks or a single check at a time.
- **Colored Output:** Enhances result readability with color-coded text.

### dbt Check Configurations

| Test Name                             | Status | Type    |
|---------------------------------------|--------|---------|
| dbt_deprecation_test.py               | active | error   |
| dbt_docs_test.py                      | active | error   |
| dbt_structure_check.py                | active | error   |
| dbt_syntax_check.py                   | active | error   |
| dbt_project_models_owner_meta_tags.py | active | error   |
| dbt_yml_check.py                      | active | error   |
| dbt_model_reference_test.py           | active | warning |
| dbt_materialization_check.py          | active | warning |
| dbt_yml_column_definition.py          | active | warning |

Checks with type `error` will block a PR merge when failing during CI. Type `warning` will only inform the user without
blocking.

For more details about the **dbt checks executed**, see further [documentation](../../orchestration/dbt_test/README.md).

## Installation

Make sure to set up the necessary Python environment and dependencies by running the following command from the
project's root directory:

```bash
make venv-setup
```

If you encounter any issues during installation, reach out to the @data-platform-oncall-engineers for support.

## Local Usage

After setting up, run the command from the project's root directory (`data/`):

```bash
run_dbt_checks [OPTIONS]
```

### Command-Line Options

See below for details about each option available with the command line tool. From terminal, you can use the `-h`
argument to access the usage information for the script.

Here is the information presented in a table format:

| **Option**                  | **Description**                                                                                                                                                            | **Example**                                                       |
|-----------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------|
| `-f, --dbt-filepath <path>` | Specifies the path where dbt models are located. Defaults to `dbt/models/analytics/marts/data`.                                                                            | `run_dbt_checks -f dbt/models/analytics/marts/contracts`          |
| `-t, --test-file <file>`    | Specifies a specific check file to execute. Only the given check will be run.                                                                                              | `run_dbt_checks -t dbt_test/dbt_docs_test.py`                     |
| `-c, --changed-files`       | Runs checks only on dbt models that have changed according to Git. Automatically fetches the list of changed files, including untracked changes.                           | `run_dbt_checks -c`                                               |
| `-l, --list-file <files>`   | Provide a custom list of files to treat as changed files for testing. This allows you to specify dbt models even if they have not been modified according to Git.          | `run_dbt_checks -l dbt/models/model_1.sql dbt/models/model_2.sql` |
| `-p, --parse`               | Runs `dbt parse` before executing any checks to ensure the project's model configurations are valid. Be sure to include a parse at least once before committing to remote. | `run_dbt_checks -p`                                               |
| `-s, --status <status>`     | Specifies which check types to run. Options include: `all` (default), `active`, `disabled`, or `test`.                                                                     | `run_dbt_checks -s test`                                          |
| `--type <type>`             | Specifies the type of dbt check and alert style. Options include: `all` (default), `error`, or `warning`.                                                                  | `run_dbt_checks --type warning`                                   |
| `--ci`                      | To be used in the `pr.yaml` workflow file to handle the execution of a pull request comment with the check's results.                                                      | This will not execute locally                                     |

#### Example Commands

<details>
<summary> Run dbt checks with a <code>test</code> status for locally changed files </summary><p></p>

   ```bash
   run_dbt_checks -s test -c
   ```

</details> 

<details>
<summary> Run a <code>parse</code>, and dbt checks with an <code>active</code> status for a specific directory of dbt models </summary><p></p>

   ```bash
   run_dbt_checks -p -f dbt/models/analytics/marts/contracts
   ```

</details>

<details>
<summary> Run a specific dbt check across a specific list of files </summary><p></p>

   ```bash
   run_dbt_checks -t dbt_test/dbt_syntax_check.py -l dbt/models/analytics/marts/contracts/deel_service_reports.sql dbt/models/analytics/marts/contracts/hris_and_gp_contract_amendments.sql
   ```

</details> 

#### Example Output

See below for an example output within the terminal for a developer to review. In this example, we are executing only a
single check, `dbt_syntax_check.py`.

<img width="912" alt="Screenshot 2024-10-16 at 7 27 42 PM" src="https://github.com/user-attachments/assets/4e3b4cae-1010-4383-b463-f20f93d466a3">

## Global Usage

We utilize this script to execute dbt Checks across a few different systems.

1. The first place that we leverage this tooling is
   the [local test suite](../../orchestration/local_test_suite/README.md).
    1. We run all dbt checks with an `active` status to ensure developers are aware of all issues prior to execution
       during CI/CD.
2. The second place that we implement this system, is the [PR workflow](../../.github/workflows/pr.yaml) during the
   CI/CD process.
    1. We execute two steps:
        1. dbt Checks with type `error` as a required step during CI
        2. dbt Checks with type `warning` as a non-required step during CI
