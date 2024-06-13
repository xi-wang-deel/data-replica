
# stg_api__raw_datadog_logs

{% docs stg_api__raw_datadog_logs__request_id %}
ID of the Deel API request.  
An API request is a message sent by a client to Deel's API to request data or perform actions, allowing clients to integrate their internal tools with Deel. This enables customizable integrations for managing payroll and compliance operations more efficiently. For more info [here](https://developer.deel.com/docs/welcome).
{% enddocs %}

{% docs stg_api__raw_datadog_logs__user_id %}
ID of the user who sent the request.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__organization_id %}
ID of the organization who sent the request.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__profile_id %}
ID of the profile who sent the request.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__oauth_client_id %}
ID of the OAuth client app.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__contract_oid %}
Oid of the contract the user created using API
{% enddocs %}

{% docs stg_api__raw_datadog_logs__base_url %}
Base url of the request.  
The base URL is the starting point for all API requests, providing the root domain where API endpoints are located.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__raw_endpoint %}
Raw endpoint of the request.  
An API endpoint is a specific URL where an API can receive requests and return responses.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__method %}
Method of the request.  
The method specifies the type of action to be performed on the API endpoint, such as get, post, put, or delete. For more info [here](https://developer.deel.com/docs/requests-1).
{% enddocs %}

{% docs stg_api__raw_datadog_logs__resource %}
Resource associated with the request.  
The resource refers to the specific data or functionality accessed through an API endpoint, like contracts, tasks, timesheets, or off-cycle payments.
The resource mapping is mainly done by grouping the `raw_endpoint ` based on the prefix names. For API reference check [here](https://developer.deel.com/reference/).
{% enddocs %}

{% docs stg_api__raw_datadog_logs__status_code %}
Status code of the request, such as 200 for successful requests, 400 for client errors, and 500 for server errors. For more info [here](https://developer.deel.com/docs/http-statuses-1#http-status-code-summary).
{% enddocs %}

{% docs stg_api__raw_datadog_logs__is_success %}
Whether the request was successful, true when `status_code` is 201 or 200.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__requested_at %}
Timestamp when the API request occured.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__response_at %}
Timestamp when the API request responded.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__resource_amount %}
The amount of a resource in response to a successful request.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__record_synced_on %}
Timestamp when the record was synced.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__resource_id %}
ID of a specific resource returned in the API response.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__resource_quantity %}
Quantity of a specific resource requested e.g. timesheets quantity.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__request %}
API request in variant. An API request is a message sent by a client to initiate an action or retrieve data.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__response %}
API response in variant. An API response is the reply from the server to the client, providing the requested data or confirming the completion of the action.
{% enddocs %}
