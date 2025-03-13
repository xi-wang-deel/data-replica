## product_features_attributes

{% docs product_features_attributes__product_item_name %}
Name of the product feature which is defined in raw.data_team.manual_product_feature_ssot.
{% enddocs %}

{% docs product_features_attributes__data_team_ownership %}
Data team that is owner of implementing and maintaining the product feature
{% enddocs %}

{% docs product_features_attributes__type %}
Either product, feature, or integration
{% enddocs %}

{% docs product_features_attributes__is_recommendable %}
Boolean that indicates if the product feature is evaluated for the product recommender
{% enddocs %}

{% docs product_features_attributes__is_golden_deel_feature %}
Boolean that indicates if the product feature is part of golden deel
{% enddocs %}

{% docs product_features_attributes__is_revenue_generating %}
Boolean that indicates if the product feature is generating revenue
{% enddocs %}

{% docs product_features_attributes__adoption_threshold_definition %}
Description of what it means for the product feature to be adopted
{% enddocs %}

{% docs product_features_attributes__recommendation_ownership %}
Owner team of the feature
{% enddocs %}

{% docs product_features_attributes__category %}
Category of the feature 
{% enddocs %}

{% docs product_features_attributes__is_migrated %}
Is the feature migrated to the new framework? 
Old framework: feature is defined in int_organization_product_features_usage_daily
New framework: feature is defined [in the features folder](https://github.com/letsdeel/data/blob/8c1da1fbbd7511180f1e0be4a9220178ebf70579/dbt/models/transformation/intermediate/core/product_data_hub/features)
{% enddocs %}
