
{% docs int_organization_product_features_usage_daily__unique_key %}
This is a unique md5 hash on date, organization_id, feature_name, and metric_name.
{% enddocs %}

{% docs int_organization_product_features_usage_daily__reporting_date %}
Date field formatted as a timestamp
{% enddocs %}

{% docs int_organization_product_features_usage_daily__organization_id %}
Foreign key to organization table
{% enddocs %}

{% docs int_organization_product_features_usage_daily__feature_category %}
This is the category of features, for example EOR which will contain all features related to the EOR Product.
{% enddocs %}

{% docs int_organization_product_features_usage_daily__feature_name %}
This is the official name for each feature. 
{% enddocs %}

{% docs int_organization_product_features_usage_daily__input_metric_1_name %}
Name of the first input metric. This is the name of the numerator.
{% enddocs %}

{% docs int_organization_product_features_usage_daily__input_metric_2_name %}
Name of the second input metric. This is the name of the denominator.
{% enddocs %}

{% docs int_organization_product_features_usage_daily__output_metric_name %}
In most cases, this the name of the output metric which is input 1 divided by input 2. It is typically represented as a percent.
{% enddocs %}

{% docs int_organization_product_features_usage_daily__input_metric_1 %}
Numerator metric value.
{% enddocs %}

{% docs int_organization_product_features_usage_daily__input_metric_2 %}
Denominator metric value.
{% enddocs %}

{% docs int_organization_product_features_usage_daily__output_metric %}
This is input 1 divided by input 2, represented as a percent.
{% enddocs %}

{% docs int_organization_product_features_usage_daily__adoption_status %}
Case when statement that depending on usage emits three values: early_adoption, adopted, no_adoption.
{% enddocs %}

{% docs int_organization_product_features_usage_daily__is_adopted %}
Boolean that indicates whether the feature is adopted by a specific organization on a specific date.
{% enddocs %}
