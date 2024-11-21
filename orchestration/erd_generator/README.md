# ERD Generator


## Overview
The code in this folder generates an ERD for dbt models within a given folder using [dbdocs](https://dbdocs.io/). 
For more details, see [Exploring ERD generation doc](https://docs.google.com/document/d/1j7XxIxACYT4JpEPv5_GCZ6IP6Of7o7G2wmJEY9QXMxE/edit?tab=t.0#heading=h.p1eg9lhthz3p).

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
- `-n` (`--project-name`, optional): sets dbdocs project's name to create. Default is `ERD Test`
- `-p` (`--password`, required): sets password for dbdocs project protection (by default projects are accessible publicly. You'll need to share the password with people who want to view the ERD)

#### Example of commands: 
* `generate_erd -n my_dbdocs_project_name -p my_password -s models/transformation/intermediate/data_internal/`
* `generate_erd -p my_password -s models/analytics/marts/fintech/stripe/fact_stripe_charges.sql`: one model selected
* `generate_erd -p my_password -s models/analytics/marts/fintech/stripe/fact_stripe_charges.sql models/analytics/marts/fintech/finance/contract_deposits.sql`: two models selected
* `generate_erd -p my_password -s contractor_balances`: one model selected
* `generate_erd -p my_password -s contractor_balances contract_deposits`: two models selected
* `generate_erd -p my_password -s models/analytics/marts/fintech/stripe/`: all models within the folder selected
* `generate_erd -p my_password -s models/analytics/marts/fintech/`: all models within the folder selected, including models in subfolders

## About the `dbdocs` command
The `generate_erd` calls the under the hoods the `dbdocs login` which necessitates some interaction with the script: 
- When prompted `Choose a login method` select `GitHub/Google`
- A window will appear in your browser - sign in using Google
- You will then be given a token, copy it and paste it in the shell (`Please input your authentication token`)
- Once done, you will then be provided a link to dbdocs.io 
- Open it and navigate to the Diagram tab
![erd_diagram_example.png](erd_diagram_example.png)

## Foreign keys declaration 
Foreign keys are declared in the `_model_description` yml files at the column level as such: 
```yml
- name: column_name
  meta:
    foreign_key:
      - ref_model: ref('reference_to_other_model')
        ref_column: other_model_primary_key
```
In order for a relationship between two entities to appear in the ERD, the foreign key needs to be declared. 
It is not enforced in our dbt project, and at the moment we do not want to enforce them.  


## Troubleshooting 
### Issues with token validationwhen login to dbdocs: 
```
✖ Validate token
 ›   Error: self-signed certificate in certificate chain
 
subprocess.CalledProcessError: Command '['dbdocs', 'login']' returned non-zero exit status 2.
```
**Deactivate VPN and run command again**. Once dbdocs project is generated you can reactivate VPN again

### `generate_erd` command not found 
```
zsh: command not found: generate_erd
```
From the root `data/` folder, **run `make venv-setup` and close terminal.** Then try running again `generate_erd` from the `dbt/` directory in a new terminal.


## Current limitations
- The `dbdocs login` command (used when calling `generate_erd` command) **does not work if the VPN is activated**.
- You are required to set a password for the dbdocs project created, as by default the project is public. You'll need to share the password to teammates if they need to view the dbdocs project
- The command do not work if an alias is set on a dbt model: in list_snowflake_objects_in_dbt_folder function, the table name is build based on the model’s name. Both should be the same. At the moment aliases are not used in our dbt project. The code will need a small refactoring if this is the case in the future.
- In order for the relationships between entities to appear on the ERD they need to be declared in the yml files. This raises the question of: 
  1. Declaring them for existing entities 
  2. Maintaining them in the future

  

  
## Possible improvements
- [ ] Leverage existing postgres foreign keys for product tables
- [ ] Leverage joins defined in lookml explores to apply foreign keys
- [ ] Refactor code so the [snowflake_object_column_infos.sql](sql_queries/snowflake_object_column_infos.sql) query is called once for all selected models (instead of called for every model)
- [ ] Refactor code so the command works even if an alias is set on the model (`list_snowflake_objects_in_dbt_folder` function)


