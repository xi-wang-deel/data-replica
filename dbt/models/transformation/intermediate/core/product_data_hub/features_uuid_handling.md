## Adding and editing PDH features

### Adding a new feature 
* create a .sql file in the `schema_change/migrations/raw` directory with the following name: `VX.X.X__DATA_XXXX_add_new_<feature_name>_pdh_feature.sql`.
  * Make sure to include the VX.X.X versioning format
  * **Make sure to include two underscores after the version number**
  * Make sure to include the jira ticket number
* paste the code snipped below into the file, and make sure to replace `<product_feature_name>` with the name of the new feature
* open a PR with the new file. Once PR is deployed the feature will be added to the `raw.data_team.manual_product_feature_ssot` table

```sql
merge into raw.data_team.manual_product_feature_ssot as target
    using (
        select UUID_STRING() as feature_uuid, '<product_feature_name>' as product_item_name
        ) as source
    on target.product_item_name = source.product_item_name
    when not matched then
        insert (feature_uuid, product_item_name)
            values (source.feature_uuid, source.product_item_name)
;
```


### Renaming an existing feature
* create a .sql file in the `schema_change/migrations/raw` with the following name: `VX.X.X_DATA-XXXX_rename_<feature_name>_pdh_feature.sql`
  * Make sure to include the VX.X.X versioning format
  * **Make sure to include two underscores after the version number**
  * Make sure to include the jira ticket number
* paste the code snipped below into the file, and make sure to replace `<current_feature_name>` and `<new_feature_name>` variables
* open a PR with the new file. Once PR is deployed the feature will be renamed in the `raw.data_team.manual_product_feature_ssot` table

```sql
update raw.data_team.manual_product_feature_ssot
set product_item_name = '<new_feature_name>'
where product_item_name = '<current_feature_name>'
;
```


### Removing a feature
* create a .sql file in the `schema_change/migrations/raw` with the following name: `VX.X.X_DATA-XXXX_remove_<feature_name>_pdh_feature.sql`
  * Make sure to include the VX.X.X versioning format
  * **Make sure to include two underscores after the version number**
  * Make sure to include the jira ticket number
* paste the code snipped below into the file, and make sure to replace `<feature_name>` with the feature name.


```sql
delete from raw.data_team.manual_product_feature_ssot where product_item_name = '<feature_name>';
```
