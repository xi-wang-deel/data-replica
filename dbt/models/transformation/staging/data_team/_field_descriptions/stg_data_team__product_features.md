# stg_data_team__product_features

{% docs stg_data_team__product_features__product_feature_id %}
Primary Key, it is always a number
{% enddocs %}

{% docs stg_data_team__product_features__feature_uuid %}
32 char UUID string unique per record
{% enddocs %}

{% docs stg_data_team__product_features__feature_name %}
String with name of the feature, in lowercase with underscores for spaces between words
{% enddocs %}

{% docs stg_data_team__product_features__ownership %}
String value for which team owns this feature
{% enddocs %}

{% docs stg_data_team__product_features__is_recommendable %}
Boolean for if this feature is used in the Product Recommendation Engine
{% enddocs %}

{% docs stg_data_team__product_features__is_revenue_generating %}
Boolean for if this product generates revenue for Deel
{% enddocs %}

{% docs stg_data_team__product_features__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs stg_data_team__product_features__dependent_on_features_list %}
Variant object with list of feature_names related to this feature
{% enddocs %}
