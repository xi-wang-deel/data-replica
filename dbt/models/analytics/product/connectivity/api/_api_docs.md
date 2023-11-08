# fact_external_api_org_activity

{% docs fact_external_api_org_activity__organization_id %}
The id of organization. Can be joined on dim_organizations.
{% enddocs %}

{% docs fact_external_api_org_activity__organization_name %}
The name of organization.
{% enddocs %}

{% docs fact_external_api_org_activity__resource_list %}
The list of resources.
{% enddocs %}

{% docs fact_external_api_org_activity__api_calls_count %}
The number of api calls.
{% enddocs %}

{% docs fact_external_api_org_activity__is_org_using_api %}
If the org is using API in that month. It is always True.
{% enddocs %}

{% docs fact_external_api_org_activity__is_org_using_api_deel_engage %}
If the org is doing calls to the endpoint /rest/v1/engage .
{% enddocs %}

{% docs fact_external_api_org_activity__is_org_using_api_not_deel_engage %}
If the org is doing calls to an endpoint that is not /rest/v1/engage .
{% enddocs %}

{% docs fact_external_api_org_activity__activity_month %}
Calendar month during which organization has 1+ integrations.
{% enddocs %}