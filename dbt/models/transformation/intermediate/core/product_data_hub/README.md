# PDH features

## How to migrate PDH features to this new framework?
Go to [Migrate a PDH feature playbook](https://docs.google.com/document/d/1XmLVgetVckGBgXSKgdFHBQCQyVFa4RS-Bi8m_kk5_FE/edit?tab=t.te3ttjxno6h9#heading=h.x7nqwxdug8sa)


## How is `dim_product_features` table built?
The model is built on top of two tables: 
* `raw.data_team.manual_product_feature_ssot`: raw table that contains a UUID for every feature. **Every feature needs 
to have a UUID in order to be in passed on to `dim_product_features`.** 
* `transformation.seeds.product_features_attributes`: [seed file](https://github.com/letsdeel/data/blob/master/dbt/data/core/product_data_hub/product_features_attributes.csv) 
that contains all the attributes information of the features. 
**Every feature needs to be included in this seed file in order to be in passed on to `dim_product_features`.**
<img width="975" alt="Image" src="https://github.com/user-attachments/assets/6048991a-c408-4f31-b90b-c140e4b2f3ec" />
  

## How to add a new feature in PDH?
1. Add the feature in the [Product Data Hub - Features List](https://docs.google.com/spreadsheets/d/177LiqbfdC5lH8pqvmA9hsj03Y5OscInTHJSq0WQ91dQ/edit?gid=16448764#gid=16448764) doc for documentation purposes.
2. Validate feature definition and implementation with Maciej Szturo and Isin Pesch
3. Upon validation, open a first PR to generate a UUID for this feature: follow [Adding a new feature step](https://github.com/letsdeel/data/tree/master/airflow/dags/sql/adhoc/pdh_features#adding-a-new-feature).
4. Once this first PR is merged and deployed, open a second PR:
   * Add a new line [in the seed file](https://github.com/letsdeel/data/blob/master/dbt/data/core/product_data_hub/product_features_attributes.csv) for the new feature. 
   * If the feature you added in the previous step is revenue generating (`is_revenue_generating = true`) then add a new line [in the seed file](https://github.com/letsdeel/data/blob/master/dbt/data/core/product_data_hub/product_features_revenue_streams.csv) for the new feature. If there are multiple revenue stream codes that belong to the same feature, each of them should be added as a new line. If you are unsure about which revenue stream belongs to the feature you have added, consult Keyvn Borges. This step is required for all features that generates revenue.
   * Use the `generate_pdh_files` CLI command to generate templates for the sql and yml files. See [this readme](https://github.com/letsdeel/data/blob/master/orchestration/generate_pdh_files/README.md) for more information 
   * Edit the sql file created to implement the logic of the feature 
   * Add the feature in the pdh_features variable in [int_pdh_daily model](https://github.com/letsdeel/data/blob/6ddd2cf8945c2208662045ee9ab62a61ecdf4f97/dbt/models/transformation/intermediate/core/product_data_hub/int_pdh_daily.sql) (if the feature should be part of PDH)
5. Once this second PR is merged and deployed, run the airflow adhoc dag to reload:
   * The feature’s model you just created 
   * `int_pdh_daily` model <br>  
   * `int_product_features` model <br>  
   **Make sure to use the `–full-refresh` argument** (otherwise the feature’s past dates won’t be generated in int_pdh_daily)


## How to rename an existing feature?
1. Update the feature name in [Product Data Hub - Features List](https://docs.google.com/spreadsheets/d/177LiqbfdC5lH8pqvmA9hsj03Y5OscInTHJSq0WQ91dQ/edit?gid=16448764#gid=16448764) and validate change with Maciej Szturo and Isin Pesch.
2. Open a PR a first PR to update the feature name in `raw.data_team.manual_product_feature_ssot`: see [Renaming an existing feature](https://github.com/letsdeel/data/tree/master/airflow/dags/sql/adhoc/pdh_features#renaming-an-existing-feature)
3. Once first PR is merged and deployed, open a second PR to update the feature name [in the seed file](https://github.com/letsdeel/data/blob/master/dbt/data/core/product_data_hub/product_features_attributes.csv) and in every dbt model/lookml file where the feature is used.
5. Once this second PR is merged and deployed, run the airflow adhoc dag to reload: 
   * The models you edited
   * `int_pdh_daily` model  
   * `int_product_features` model
   **Make sure to use the `–full-refresh` argument**

     
## Feature models guidelines
* Model must be named: `int_pdh_feature_<feature_name>`.
* Model must be incremental.
* `product_data_hub` tag should be present.
* Model must be clustered by `reporting_date`
* The first CTE of the moel should be a spine using `int_pdh_daily_organization_spine` + incremental logic
* Optional additional CTEs should be used to implement the specific logic of the feature.
* There should be a `joined` CTE selecting from the spine and joining to optional CTEs. 
This CTE should be at the organization_id | reporting_date grain.
* After the `joined` CTE, 1 CTE per metric should then be declared. (e.g. `adoption_metric` CTE, `activation_metric` CTE...)
* These metric CTEs should then be unioned together in the `final` CTE.
* There should be an inner join to `int_product_features` on the feature_name column.
* Unique key should be declared and composed of: `reporting_date`, `organization_id`, `feature_name`, `metric_category`
* The model description yml file should be generated with the [generate_pdh_files.py](../../../../../../orchestration/generate_pdh_files/generate_pdh_files.py) CLI command.

CI checks have been implemented to make sure these guidelines are followed. <br> 
Please rely on the [generate_pdh_files.py](../../../../../../orchestration/generate_pdh_files/generate_pdh_files.py) CLI command to generate the model as you won't have issues with the CI 


## `int_pdh_daily` model
This model incrementally unions all selected features in a single model. <br>
If you want a feature to be included in it, you need to add it in the list variable inside `int_pdh_daily`. <br>
This model aims to replace the old `int_organization_product_features_usage_daily` model.


## Incremental reload of `int_organization_product_features_usage_monthly`
[See this documentation
](https://docs.google.com/document/d/1J2fnCwGdRB7nyBZwhB2Fcpx56M32oEAuDwX8CrJcagw/edit?tab=t.0)
