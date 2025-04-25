
{% docs int_profile_features_daily__unique_key %}
This is a unique md5 hash on date, profile_id, feature_name, and metric_name.
{% enddocs %}

{% docs int_profile_features_daily__date %}
Date field formatted as a timestamp
{% enddocs %}

{% docs int_profile_features_daily__profile_id %}
Foreign key to profile table
{% enddocs %}

{% docs int_profile_features_daily__organization_id %}
Foreign key to organization table
{% enddocs %}

{% docs int_profile_features_daily__feature_category %}
This is the category of features, for example Cards which will contain all features related to the Deel Card Product.
{% enddocs %}

{% docs int_profile_features_daily__feature_name %}
This is the official name for each feature. 
{% enddocs %}

{% docs int_profile_features_daily__metric_name %}
TBD
{% enddocs %}

{% docs int_profile_features_daily__metric_result %}
TBD
{% enddocs %}


