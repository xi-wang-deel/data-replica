# Data Repository
Core repository for Deel data platform and analytics.

## Contributing
If you want to contribute to this repo and make it better, your help is very welcome. We welcome anyone to open a PR here to suggest a change.

## Access & Configuration
See below for a Data Team guide for accessing and configuring various tools, including Palo Alto VPN, GitHub, dbt, and more.
* [Data Team Tools Setup](https://wiki.deel.network/i/6186)

## Helpful Links
We store different Guidelines within our repository for guiding the team on best practices and standards. See below for a list of team-wide guidelines.
* [GitHub Guidelines](standards/github/README.md)
* [Analytics Engineering Guidelines](standards/analytics_engineering/README.md) 

## Command Line Tools
See below for a variety of command line tools available within the project.
* [run_local_tests](orchestration/local_test_suite/README.md): a command to execute a combined suite of tests, including SQL lint, Python Lint, and dbt Checks
* [run_dbt_nodes](orchestration/run_dbt_nodes_pkg/README.md): a command to execute a build/run/test command against all changed files locally
* [run_dbt_checks](orchestration/run_dbt_checks_pkg/README.md): a command to execute dbt validation checks across a given list of files, file path, or local changes


## 🛠️ Makefile Commands

This Makefile provides helpful commands to automate setup and development tasks, especially for working with dbt and Snowflake projects. Commands are grouped by functionality.

---

### 📉 Help

#### `help`

> Prints all available commands with descriptions.

---

### 🧹 Python Virtual Environment Setup

#### `venv-setup`

> Full setup: cleans existing env, creates new one, installs dependencies.
>
> Runs:
>
> * `clean`
> * `create-virtualenv`
> * `install-requirements`

#### `clean`

> Deletes the `venv` directory to reset your environment.

#### `create-virtualenv`

> Creates a virtual environment in `venv/` using Python 3.10 if it doesn’t already exist.

#### `install-requirements`

> Activates the virtual environment, installs:
>
> * Python packages from `dev_requirements.txt`
> * Your local package in editable mode (`pip install -e .`)
> * Also touches an `.env` file

---

### 📊 dbt Environment Setup

#### `prepare-dbt`

> Prepares your local dbt environment.
>
> Runs:
>
> * `init-dbt-dir`
> * `setup-env-vars`

#### `init-dbt-dir`

> Ensures the `.dbt/` directory and `profiles.yml` exist under your home directory.

#### `setup-env-vars`

> Appends necessary `export` statements to your `~/.zshrc`, including:
>
> * Snowflake DB environment variables
> * `DBT_PROFILES_DIR`, `DBT_PROJECT_DIR`, and `PATH` updates
> * Adds `dbtc` alias for `dbt --cache-selected-only`

#### `verify-zshrc`

> Creates a `~/.zshrc` file if it doesn’t exist.

#### `dbt-env-switch`

> Adds aliases to switch between `DEV` and `SAND` dbt environments by exporting the right Snowflake variables. It also ensures old aliases are removed before redefining.

---

### 📁 Snowflake Environment Variables

Defined at the top of the Makefile:

* `SNOWFLAKE_ANALYTICS_DB`
* `SNOWFLAKE_TRANSFORMATION_DB`
* `SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB`
* `SNOWFLAKE_PEOPLE_ANALYTICS_DB`
* `SNOWFLAKE_DATA_SCIENCE_DB`
* `SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB`

These are used throughout to configure dbt for the correct environment.

---

> Tip: After running any environment setup command, **restart your terminal or source your `~/.zshrc`** to apply changes.
