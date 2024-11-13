# ERD Generator


## Overview
The code in this folder generates an ERD for dbt models within a given folder using [dbdocs](https://dbdocs.io/). 
For more details, see [Exploring ERD generation doc](https://docs.google.com/document/d/1j7XxIxACYT4JpEPv5_GCZ6IP6Of7o7G2wmJEY9QXMxE/edit?tab=t.0#heading=h.p1eg9lhthz3p).

In broad terms, here are the steps involved in this code: 
- from a dbt folder, get all snowflake corresponding entities (tables & views), from the `transformation.stg_dbt_manifest_deel.stg_dbt_manifest_deel__nodes` model.
- get all the columns information for these entities, from snowflake's information schema
- get model's primary and foreign keys from the model description yml file (see next section for foreign keys)
- generate DDL statements for every model and store them in a tmp sql file 
- convert the .sql into a .dbml file using the [dbml package](https://github.com/holistics/dbml?tab=readme-ov-file)
- process the .dbml file with the `dbdocs` package to generate the ERD


## Execution
To generate the ERD, execute the command `generate_erd` from the `data/` root folder. If not already done you might need to execute the command `pip install -e .` and to open a new terminal.
Arguments available for the `generate_erd` command: 
- `-f` (`--dbt-folder`, optional): specifies the dbt folder for which to generate the ERD. Default is `models/transformation/intermediate/data_internal/` 
- `-n` (`--project-name`, optional): sets dbdocs project's name to create. Default is `data_internal`
- `-p` (`--password`, optional): sets password for dbdocs project protection. Although this argument is optional it is strongly recommended to use it otherwise the ERD generated will be publicly available. See Current limitations.

Example of command: `generate_erd -f models/transformation/intermediate/data_internal/ -n data_internal -p my_password`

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




## Current limitations
- The `dbdocs login` command (used when calling `generate_erd` command) will not work if the VPN is activated.
- On dbdocs free plan it is not possible to generate a private project. The command generates a public project that is protected with a password (set with the -p argument)
- The command do not work if an alias is set on a dbt model: in list_snowflake_objects_in_dbt_folder function, the table name is build based on the model’s name. Both should be the same. At the moment aliases are not used in our dbt project. The code will need a small refactoring if this is the case in the future.
- In order for the relationships between entities to appear on the ERD they need to be declared in the yml files. This raises the question of: 
  1. Declaring them for existing entities 
  2. Maintaining them in the future

  


