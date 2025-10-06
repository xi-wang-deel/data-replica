# fact_api_org_monthly_activity

{% docs fact_api_org_monthly_activity__is_org_actively_using_api %}
Flag whether the organization has actively used Deel API in a given month.  
Active usage implies that organization making at least 1 post, patch, put or delete request or 4 get request in a given month.
{% enddocs %}

{% docs fact_api_org_monthly_activity__is_org_subscribed_to_webhook %}
Flag whether the organization has subscribed to a webhook in a given month.  
Active subscription implies that the webhook status must be enabled and not deleted.
{% enddocs %}

{% docs fact_api_org_monthly_activity__is_org_monthly_using_gp_endpoint %}
Flag whether the organization has actively used GP endpoint in a given month.  
Active usage implies that organization making at least 1 post, patch, put or delete gp request or 4 get gp request in a given month.
{% enddocs %}

{% docs fact_api_org_monthly_activity__request_type %}
Type of API usage activity, can be from Deel API requests or webhook subscriptions.
- `direct`: request made without an OAuth client id
- `indirect`: request made with an OAuth client id or webhook subscription URL contains zapier.com
- `internal`: request made to internal or engage endpoint or webhook subscription URL contains deel.com
{% enddocs %}
