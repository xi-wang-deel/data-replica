
{% docs int_hris_profile_features_daily__unique_key %}
This is a unique md5 hash on reporting_date, hris_profile_id, feature_name, and metric_name.
{% enddocs %}

{% docs int_hris_profile_features_daily__reporting_date %}
Date field formatted as a timestamp
{% enddocs %}

{% docs int_hris_profile_features_daily__hris_profile_id %}
Foreign key to HRIS profile
{% enddocs %}

{% docs int_hris_profile_features_daily__organization_id %}
Foreign key to organization table
{% enddocs %}

{% docs int_hris_profile_features_daily__feature_category %}
This is the category of features, for example EOR which will contain all features related to the EOR Product.
{% enddocs %}

{% docs int_hris_profile_features_daily__feature_name %}
This is the official name for each feature. 
{% enddocs %}

{% docs int_hris_profile_features_daily__metric_name %}
Name of the metric we want to report.
{% enddocs %}

{% docs int_hris_profile_features_daily__metric_result %}
Numeric value of a metric we want to report.
{% enddocs %}


