# int_pdh_compare_features_implementations

{% docs int_pdh_compare_features_implementations__is_migrated %}
Has the feature been migrated to the new framewrork?
In order to achieve the migration we want all features to be migrated.
If a feature needs to be migrated you need to update [the seed file](https://github.com/letsdeel/data/blob/master/dbt/data/core/product_data_hub/product_features_attributes.csv)
{% enddocs %}

{% docs int_pdh_compare_features_implementations__is_migratable %}
Is the feature ready to be migrated?
If the feature has been implemented in the new framework (see [How to add a new feature in PDH?](https://github.com/letsdeel/data/blob/5e72b9a232ae0fe2a60a0a317cfd17df323538c4/dbt/models/transformation/intermediate/core/product_data_hub/README.md#how-to-add-a-new-feature-in-pdh)), 
this boolean indicates if the implementation matches with the one from the old framework (`int_organization_product_features_usage_daily`).
Boolean is true if both `avg_pct_cnt_orgs_diff` and `avg_pp_adoption_diff` are less than 0.5
{% enddocs %}

{% docs int_pdh_compare_features_implementations__avg_pct_cnt_orgs_diff %}
For a given feature, average difference of number of distinct organizations between 
int_organization_product_features_usage_daily and int_pdh_daily. 
Average is calculated over the last 45 days. 
Number is expressed as a percentage. 
{% enddocs %}

{% docs int_pdh_compare_features_implementations__avg_pp_adoption_diff %}
For a given feature, average difference of percentage of organizations that have adopted the feature. 
Average is calculated over the last 45 days.
Number is expressed as a difference of percentage points. 
{% enddocs %}
