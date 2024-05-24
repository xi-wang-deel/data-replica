# fact_api_org_monthly_activity

{% docs fact_api_org_monthly_activity %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Dmytro Soliannyk, API  
**Model description**: This table returns active months of organizations using API. One row per organization_id per month.  
Active implies that organization is actively using Deel API or has a webhook subscription in a given month.
{% enddocs %}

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

# fact_api_org_daily_activity

{% docs fact_api_org_daily_activity__resource %}
platform resource the request is using
{% enddocs %}

{% docs fact_api_org_daily_activity__api_version %}
The API version used e.g. v1, v2 or v3.
{% enddocs %}

{% docs fact_api_org_daily_activity__count_post %}
number of requests that are using POST request type
{% enddocs %}

{% docs fact_api_org_daily_activity__count_patch %}
number of requests that are using PATCH request type
{% enddocs %}

{% docs fact_api_org_daily_activity__count_delete %}
number of requests that are using DELETE request type
{% enddocs %}

{% docs fact_api_org_daily_activity__count_put %}
number of requests that are using PUT request type
{% enddocs %}

{% docs fact_api_org_daily_activity__count_get %}
number of requests that are using GET request type
{% enddocs %}

{% docs fact_api_org_daily_activity__org_monthly_write_counts %}
monthly number of write requests per organization  
{% enddocs %}

{% docs fact_api_org_daily_activity__org_monthly_get_counts %}
monthly number of GET requests per organization
{% enddocs %}

{% docs fact_api_org_daily_activity__org_monthly_is_org_monthly_active %}
Flag whether the organization has actively used Deel API in a given month.  
Active usage implies that organization making at least 1 post, patch, put or delete request or 4 get request in a given month.
{% enddocs %} 

{% docs fact_api_org_daily_activity__org_monthly_gp_write_counts %}
monthly number of write requests per organization for gp api endpoints
{% enddocs %}

{% docs fact_api_org_daily_activity__org_monthly_gp_get_counts %}
monthly number of GET requests per organization for gp api endpoints
{% enddocs %}

{% docs fact_api_org_daily_activity__is_org_monthly_using_gp_endpoint %}
Flag whether the organization has actively used GP endpoint in a given month.  
Active usage implies that organization making at least 1 post, patch, put or delete gp request or 4 get gp request in a given month.
{% enddocs %} 

{% docs fact_api_org_daily_activity__monthly_unique_resource_used_array %}
array of number of resource used in text
{% enddocs %}

{% docs fact_api_org_daily_activity__monthly_unique_resource_used_count %}
monthly unique number of resource used
{% enddocs %}

{% docs fact_api_org_daily_activity__count_monthly_distinct_worker_id %}
count monthly distinct worker id; worker id is defined as the first string between the two "/ /" after /workers. E.g. /rest/v1/gp/workers/{worker_id}/payslips
{% enddocs %}

{% docs fact_api_org_daily_activity__count_monthly_distinct_gp_worker_id %}
count monthly distinct worker id; worker id is defined as the first string between the two "/ /" after /workers. E.g. /rest/v1/gp/workers/{worker_id}/payslips
{% enddocs %}

{% docs fact_api_org_daily_activity__request_type %}
Type of API request. Can be one of:
- `direct`: request made without an OAuth client id
- `indirect`: request made with an OAuth client id
- `internal`: request having the internal header or internal endpoint
{% enddocs %}

# fact_webhook_events

{% docs fact_webhook_events %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Dmytro Soliannyk, API  
**Model description**: This model returns webhook events, one row per event. Every webhook subscription by the client results in Deel sending events to the url in webhook subscription.
{% enddocs %}


# fact_api_requests

{% docs fact_api_requests %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Dmytro Soliannyk, API  
**Model description**: This model returns API requests (calls) to Deel API, one row per request.
{% enddocs %}

{% docs fact_api_requests__status_code_category %}
Category of HTTP status codes.
- 2xx: successful responses
- 4xx: client-side errors
- 5xx: server-side errors
{% enddocs %}

# fact_webhook_subscriptions_daily

{% docs fact_webhook_subscriptions_daily %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Dmytro Soliannyk, API  
**Model description**: This model returns active webhook subscriptions for each day, with one row per day per webhook.
{% enddocs %}

# dim_webhooks

{% docs dim_webhooks %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Dmytro Soliannyk, API  
**Model description**: This model returns webhooks created on Deel API.  
Webhooks are automated messages sent by Deel in response to platform events, enabling clients to subscribe to data changes and receive notifications. Typical uses include sending Slack notifications or real-time updates to HRIS. For more info [here](https://developer.deel.com/docs/webhooks).
{% enddocs %}

# fact_api_gmv

{% docs fact_api_gmv %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Dmytro Soliannyk, API  
**Model description**: This model returns GMV of transactions handled by Deel API. It includes various transactions like the amount of off-cycle payments, invoice adjustments, task payments or contract adjustments etc.
{% enddocs %}

{% docs fact_api_gmv__hourly_report_id %}
ID of the timesheet associated with API request, reference to `hourly_report_id`.
{% enddocs %}

{% docs fact_api_gmv__gmv_amount_usd %}
The total transaction value handled by Deel API in USD.
{% enddocs %}

{% docs fact_api_gmv__processed_at %}
Timestamp when the transaction was processed. For activities like creating an off-cycle payment, task or invoice adjustment, it corresponds to the API request time, for GMV of the contracts created via API, it corresponds to the invoice issue time.
{% enddocs %}
