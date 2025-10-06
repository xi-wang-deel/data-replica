# Row Level Comparison Macro

This document provides an overview of the key areas associated with the QC Macro tool, including its context, procedure, and instructions on how to use it effectively. This tool facilitates row level testing between local and production environments.

## Intro

The QC Macro Tool serves as a valuable resource for users who need to identify differences between different versions of a model. This process can be useful for when Data Team members are refactoring existing models, with the expectation that no data changes. By comparing column-level changes and highlighting comparison failures, the tool enables users to gain clarity on discrepancies and inconsistencies within their models.

## Context

The macro is essentially executing the procedure outlined in this document: [Refactor Quality Control (QC) Guide](https://docs.google.com/document/d/13aMVNVoTQWja-spAXf5F3TyIDNVYV6sIzxgSOO8eWAs/edit)

### Macro Procedure

The QC Macro Tool follows a systematic procedure to perform the row-level comparison. The steps involved in this process are as follows:

<details>
<summary> 1) Analyze the information schema of two models to identify columns sharing the same data type and naming conventions. </summary><p></p>

* We only compare same columns as we are utilizing a UNION and then intersect/minus. If we were to include other columns, we would break the union. 
* NOTE:
  * type FLOAT can have errors due to rounding 
  * type ARRAY can have changing order in consecutive runs
</details>

<details>
<summary> 2) Generate a list of columns that match between the two models. </summary><p></p>

* Output a warning message around columns NOT tested.
  * <img width="486" alt="Screenshot 2023-06-27 at 11 34 43 AM" src="https://github.com/letsdeel/data/assets/102390158/7b26503d-ae38-4cfa-b48a-3579baaa023f">
* In the case that a column has a changed data type, or a new name and the aliasing is not specified in the config.yml - you will see that we do not test with these columns. Below is a warning message you will see in the case that you have untested columns:
</details>

<details>
<summary> 3) Compare both models using all matching columns to obtain a general overview of matching rows. </summary><p></p>

* If no differences are found, generate a success message and conclude the output logging.
* If differences are detected, proceed with comparing all columns in the matching list.
</details>

<details>
<summary> 4) Perform a detailed comparison for each column, utilizing the model's primary key (PK) and recording the results in separate log outputs. </summary><p></p>

* If no differences are identified during the column comparison, generate a success message.
* If differences are found, generate a failure message and log a sample of the erroneous records per column.
</details>

### How to Use

Demo Video 🎦: [QC Macro Demo Video](https://drive.google.com/file/d/1K6qdXxxK5SMTFuzCZ4SHJWe2eEKU3Blu/view)

To effectively utilize the QC Macro Tool in dbt, follow these steps:

<details>
<summary> 1) As a preliminary step, you need to make sure to run/build your development models. The macro DOES NOT perform these steps in the process of comparison. </summary><p></p>

* You need to build your local environment from scratch. This is to ensure that all data aligns with the latest build in production.
* If we do not build all model, please note you may see differences in data that was recently added/modified.
</details>

<details>
<summary> 2) Access the macro in our dbt project under path - <code>data/dbt/macros/compare_models.sql</code> </summary><p></p>

* This file contains the query logic from our QC process. This will utilize Jinja to templatize the query around a set of parameters provided by the user in the next step.
* At the top of this file, you will find comment lines with the command to execute locally.
</details>

<details>
<summary> 3) Open the configuration file at path - <code>data/compare_models_config.yml</code> </summary><p></p>

<img width="728" alt="Screenshot 2023-06-27 at 8 48 02 AM" src="https://github.com/letsdeel/data/assets/102390158/28fadaa2-0d15-4f5f-92c9-e5d6464fde15">
</details>

<details>
<summary> 4) Update the configuration file to have your needed inputs. </summary><p></p>

This will compare `TRANSFORMATION.DEEL_PUBLIC.STG_DEEL_PUBLIC__PROFILE` (Production env) vs. `DEV_TRANSFORMATION.DEEL_PUBLIC.STG_DEEL_PUBLIC__PROFILE` (Development env)

1. If you have your own sandbox environment, then it will use that: e.g., `SAND_TREVORP_TRANSFORMATION.DEEL_PUBLIC.STG_DEEL_PUBLIC__PROFILE`
2. The primary key (PK) argument is required to be unique as we leverage this value to set up individual column comparisons. 
3. Lastly the renamed column argument will accept a dictionary of value pairs. In the example below, we will compare the column `LAST_LOGIN` in Production, with the column `LAST_LOGIN_AT` in the Development environment. This way we can refactor to adhere to standards, while still having proper testing capabilities

<img width="774" alt="Screenshot 2023-06-27 at 11 35 45 AM" src="https://github.com/letsdeel/data/assets/102390158/e80d0c81-bee1-499f-b9a8-9110a0284dd4">

**Notes**
* The renamed_columns list is used for telling the macro, if certain columns have been renamed but we still wish to compare them. 
  * E.g., we rename a field a boolean field “employee” to “is_employee” we can include that as “employee”: “is_employee”.
* In the case that you want to *exclude a renamed column*, simply **add the original column naming to the `exclude_columns` argument**. The macro will append the new renamed column name to ensure exclusion in all comparison.
</details>

<details>
<summary> 5) Run the command <code>dbt run-operation compare_models --args "$(cat ../compare_models_config.yml)"</code> in terminal and view the output logs in your terminal console. </summary><p></p>

Example Output
![Screenshot 2023-06-27 at 11 38 47 AM](https://github.com/letsdeel/data/assets/102390158/0ec002f6-dd83-4c0f-96ec-439f555f8d57)

(a lot of columns on this table….)
![Screenshot 2023-06-27 at 11 39 05 AM](https://github.com/letsdeel/data/assets/102390158/7d4036da-6c8e-42fc-81dc-b763add1a5b0)

</details>

## Conclusion

The QC Macro Tool in dbt serves as a powerful mechanism for identifying differences between a development model and a specified database or model. By following this guide and utilizing the tool effectively, users can gain valuable insights into the changes made, facilitating a better understanding of their models and aiding in troubleshooting efforts.
