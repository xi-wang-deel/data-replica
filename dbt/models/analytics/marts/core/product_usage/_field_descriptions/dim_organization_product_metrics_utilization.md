# dim_organization_product_metrics_utilization

{% docs dim_organization_product_metrics_utilization__unique_key %}
Unique key for each row. Unique at intersection of Organization ID and Feature Name.
{% enddocs %}

{% docs dim_organization_product_metrics_utilization__platform_created_date %}
Date field indicating when that Organization was created on platform.
{% enddocs %}

{% docs dim_organization_product_metrics_utilization__feature_created_date %}
Date field indicating when a feature first appeared in the product data hub model. We use it to calculate time to adopt whenever feature was created after an org was created in our system.
{% enddocs %}

{% docs dim_organization_product_metrics_utilization__first_adopted_date %}
Date field indicating the first date an Organization's usage of a feature entered the Adopted status
{% enddocs %}

{% docs dim_organization_product_metrics_utilization__days_to_value %}
This is the delta, in days, between:
- first adopted date and organization created date, when organization was created after feature
- first adopted date and feature created date, when organization was created before feature
{% enddocs %}
