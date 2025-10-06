# generate_pdh_files command

⚠️ Before running the command make sure to execute `make venv-setup`. <br>
⚠️ You need to execute it from the root of the repository.

The `generate_pdh_files` command is used to generate the PDH template files for a given feature. <br>
Check [this spec doc](https://docs.google.com/document/d/1XmLVgetVckGBgXSKgdFHBQCQyVFa4RS-Bi8m_kk5_FE/edit?tab=t.9nureyri5vip#heading=h.i700j1uoncgj) for more information.

**Arguments (they are all mandatory):**
* `--feature-name` or `-f`: name of the feature in `transformation.seed.product_features_attributes`.
* `--feature-category` or `-c`: category of the feature in `transformation.seed.product_features_attributes`.
* `--group` or `-g`: Github team that is owner of the model. Should be in `dbt/models/groups.yml`.

**Output:**
* If it does not already exist, a new folder in `dbt/models/transformation/intermediate/core/product_data_hub/features` named after the feature category.
* A `.sql` file named after the feature name that contains a SQL template query. This query is to be updated in order to implement the feature
* Inside this folder, if it does not already exist, a new `_model_descriptions` folder
* A `.yml` file named after the feature name. Contains standard metadata and tests for the model. This file should not be updated (only the group can be changed if needed).

**Example:**
```bash
generate_pdh_files -f hris_contracts -c contract_type -g deelhr_engage_onboarding
```
