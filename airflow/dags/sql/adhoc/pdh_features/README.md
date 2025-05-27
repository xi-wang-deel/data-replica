## Adding and editing PDH features

### Adding a new feature 
* create a .sql file in the `airflow/dags/sql/adhoc/pdh_features` directory (e.g. `add_feature_xyz.sql`)
* paste the code snipped below into the file, and make sure to replace `product_feature_name` with the name of the new feature
* open a PR with the new file. Once PR is deployed the feature will be added to the `raw.data_team.manual_product_feature_ssot` table

```sql
set product_feature_name = 'product_feature_name';
merge into raw.data_team.manual_product_feature_ssot as target
    using (
        select UUID_STRING() as feature_uuid, $product_feature_name as product_item_name
        ) as source
    on target.product_item_name = source.product_item_name
    when not matched then
        insert (feature_uuid, product_item_name)
            values (source.feature_uuid, source.product_item_name)
;
```


### Renaming an existing feature
* create a .sql file in the `airflow/dags/sql/adhoc/pdh_features` directory (e.g. `rename_feature_xyz.sql`)
* paste the code snipped below into the file, and make sure to replace `current_name` and `new_name` variables
* open a PR with the new file. Once PR is deployed the feature will be renamed in the `raw.data_team.manual_product_feature_ssot` table

```sql
set current_name = 'current_feature_name';
set new_name = 'new_feature_name';
update raw.data_team.manual_product_feature_ssot
set product_item_name = $new_name
where product_item_name = $current_name
;
```


### Removing a feature
* create a .sql file in the `airflow/dags/sql/adhoc/pdh_features` directory (e.g. `remove_feature_xyz.sql`)
* paste the code snipped below into the file, and make sure to replace `name` with the feature name.


```sql
delete from raw.data_team.manual_product_feature_ssot where product_item_name = 'name';
;
```
