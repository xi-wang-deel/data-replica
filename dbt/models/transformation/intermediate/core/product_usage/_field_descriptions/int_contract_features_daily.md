
{% docs int_contract_features_daily__unique_key %}
This is a unique md5 hash on date, contract_id, feature_name, and metric_name.
{% enddocs %}

{% docs int_contract_features_daily__date %}
Date field formatted as a timestamp
{% enddocs %}

{% docs int_contract_features_daily__contract_id %}
Foreign key to contract table
{% enddocs %}

{% docs int_contract_features_daily__organization_id %}
Foreign key to organization table
{% enddocs %}

{% docs int_contract_features_daily__contract_type_main %}
The main contract type values are ic, gp, eor, peo, hris, and cmod.
{% enddocs %}

{% docs int_contract_features_daily__feature_category %}
This is the category of features, for example EOR which will contain all features related to the EOR Product.
{% enddocs %}

{% docs int_contract_features_daily__feature_name %}
This is the official name for each feature. 
{% enddocs %}

{% docs int_contract_features_daily__metric_name %}
TBD
{% enddocs %}

{% docs int_contract_features_daily__metric_result %}
TBD
{% enddocs %}


