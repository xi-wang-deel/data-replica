# ERD Generator


## Overview
The code in this folder generates an ERD for selected dbt models [dbdocs](https://dbdocs.io/). 
For more details, see [Exploring ERD generation doc](https://docs.google.com/document/d/1j7XxIxACYT4JpEPv5_GCZ6IP6Of7o7G2wmJEY9QXMxE/edit?tab=t.0#heading=h.p1eg9lhthz3p).

![erd_diagram_example.png](erd_diagram_example.png)

In broad terms, here are the steps involved in this code: 
- from a set of selected dbt nodes, get all snowflake corresponding entities (tables & views), from the `transformation.stg_dbt_manifest_deel.stg_dbt_manifest_deel__nodes` model.
- get all the columns information for these entities, from snowflake's information schema
- get model's primary and foreign keys from the model description yml file (see next section for foreign keys)
- generate DDL statements for every model and store them in a tmp sql file
- convert the .sql into a .dbml file using the [dbml package](https://github.com/holistics/dbml?tab=readme-ov-file)
- process the .dbml file with the `dbdocs` package to generate the ERD


## Execution
To generate the ERD, execute the command `generate_erd` from the `dbt/` folder.
Arguments available for the `generate_erd` command: 
- `-s` (`--selector`, required): Select dbt models (just like a dbt run command). Can be a dbt folder as well.
- `-c` (`--columns`): Select columns to be included in the ERD. all: all columns, ids: only primary keys and foreign keys. Default is ids 
- `-n` (`--project-name`): sets dbdocs project's name to create.
- `-p` (`--password`): sets password for dbdocs project protection (by default projects are accessible publicly. You'll need to share the password with people who want to view the ERD)

#### Example of commands: 
* `generate_erd -n my_dbdocs_project_name -p my_password -s models/transformation/intermediate/data_internal/`
* `generate_erd -s models/analytics/marts/fintech/stripe/fact_stripe_charges.sql`: one model selected
* `generate_erd -s models/analytics/marts/fintech/stripe/fact_stripe_charges.sql models/analytics/marts/fintech/finance/contract_deposits.sql`: two models selected
* `generate_erd -s contractor_balances`: one model selected
* `generate_erd -s contractor_balances contract_deposits`: two models selected
* `generate_erd -s models/analytics/marts/fintech/stripe/`: all models within the folder selected
* `generate_erd -s models/analytics/marts/fintech/`: all models within the folder selected, including models in subfolders


## Env variables
You can optionally define the project name and the password as environment variables in your `.env` file: 
* `DBDOCS_PROJECT_NAME`: optional, autofill the `-n` argument when set
* `DBDOCS_PROJECT_PASSWORD`: optional, autofill the `-p` argument when set
* **`DBDOCS_TOKEN`: required to be set to generate the ERD**. When running a `generate_erd` command if you see the message ```⚠️ DBDOCS_TOKEN env variable is not defined, please login to dbdocs from your browser``` follow these instructions:
  * Select GitHub/Google login method
  * A new page will open in your browser, sign in with Google
  * An authentication token will be given to you, paste it in your terminal (`Please input your authentication token`)
  * You will be given an access token in the terminal: use it to set your `DBDOCS_TOKEN` env variable (`👉 Set DBDOCS_TOKEN env variable with access token just above and then press enter`)
  * Once you set the `DBDOCS_TOKEN` env variable with the access token, press enter: the ERD will then be generated


## Foreign keys declaration 
Foreign keys are declared in the `_model_description` yml files at the column level as such: 
```yml
- name: column_name
  meta:
    foreign_key:
      - ref_model: ref('model1')
        ref_column: pk_model1
      - ref_model: ref('model2')
        ref_column: pk_model2
```

In order for a relationship between two entities to appear in the ERD, the foreign key needs to be declared. 
They are not required in our dbt project.  


## Troubleshooting 

### `user not found` error 
Make sure you have a `.env` file in the `data/` folder with the following content: 
```
EMAIL=your-deel-email
SNOWFLAKE_ACCOUNT=dd28057.eu-west-1
ROLE=DEVELOPER
WAREHOUSE=DEV
```


### `generate_erd` command not found 
```
zsh: command not found: generate_erd
```
From the root `data/` folder, **run `make venv-setup` and close terminal.** Then try running again `generate_erd` from the `dbt/` directory in a new terminal.

### Issue when installing dbdocs package: 
```
FileNotFoundError: [Errno 2] No such file or directory: 'dbdocs'
```
Add the following two lines in your local `~/.zshrc` file:
```
export PATH="$PATH:/usr/local/lib/node_modules"
export PATH="$PATH:$(npm config get prefix)/bin"
```


### Issue with token validation when login to dbdocs: 
```
✖ Validate token
 ›   Error: Invalid token. Please login again and/or check your DBDOCS_TOKEN.
 
subprocess.CalledProcessError: Command '['dbdocs', 'build', 'outputs/erd_creation.dbml', '--project', 'project_name', '-p', 'password']' returned non-zero exit status 2.
```
**Deactivate VPN and run command again**. Once dbdocs project is generated you can reactivate VPN again



## Current limitations
- The `dbdocs login` command (used when calling `generate_erd` command) **does not work if the VPN is activated**.
- You are required to set a password for the dbdocs project created (either using the -p argument, or by setting it in your `DBDOCS_PROJECT_PASSWORD` env variable), as by default the project is public. You'll need to share the password to teammates if they need to view the dbdocs project
- The command do not work if an alias is set on a dbt model: in list_snowflake_objects_in_dbt_folder function, the table name is build based on the model’s name. Both should be the same. At the moment aliases are not used in our dbt project. The code will need a small refactoring if this is the case in the future.
- In order for the relationships between entities to appear on the ERD they need to be declared in the yml files.
- The ERD will only be generated for models materialized in `ANALYTICS`, `TRANSFORMATION` or `CUSTOMER_ANALYTICS_REPORTING` databases

  
## Future improvements
- [ ] Leverage existing postgres foreign keys for product tables
- [ ] Leverage joins defined in lookml explores to apply foreign keys
- [ ] Refactor code so the command works even if an alias is set on the model (`list_snowflake_objects_in_dbt_folder` function)


