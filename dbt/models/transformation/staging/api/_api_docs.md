# stg_api__forex  

{% docs api_forex__effective_at %}
Timestamp at which the conversion rate is effective
{% enddocs %}

{% docs api_forex__from_currency %}
ISO 4217 code of the origin currency for exchange calculation. It's only USD for now.
{% enddocs %}

{% docs api_forex__to_currency %}
ISO 4217 code of the output currency for exchange calculation
{% enddocs %}

{% docs api_forex__rate %}
Currency exchange rate for the recorded timestamp
{% enddocs %}

{% docs api_forex__inserted_at %}
Timestamp when the data was ingested
{% enddocs %}




# stg_api__raw_datadog_logs

{% docs api_raw_datadog_logs__request_id %}
Internal technical id of the api request
{% enddocs %}

{% docs api_raw_datadog_logs__user_id %}
Id of the user who sent the request
{% enddocs %}

{% docs api_raw_datadog_logs__organization_id %}
Organization id of the user who sent the request
{% enddocs %}

{% docs api_raw_datadog_logs__profile_id %}
Id of the profile who sent the request
{% enddocs %}

{% docs api_raw_datadog_logs__oauth_client_id %}
Id of the oauth client
{% enddocs %}

{% docs api_raw_datadog_logs__contract_oid %}
Oid of the contract the user created using API
{% enddocs %}

{% docs api_raw_datadog_logs__base_url %}
Base url of the request
{% enddocs %}

{% docs api_raw_datadog_logs__raw_endpoint %}
Raw endpoint of the request
{% enddocs %}

{% docs api_raw_datadog_logs__method %}
Method of the request, including 'delete', 'get', 'patch', 'post'
{% enddocs %}

{% docs api_raw_datadog_logs__resource %}
Platform resource the request is using
{% enddocs %}

{% docs api_raw_datadog_logs__status_code %}
Status codes of the request
{% enddocs %}

{% docs api_raw_datadog_logs__is_success %}
Whether the request was successful, true when status code is 201 or 200
{% enddocs %}

{% docs api_raw_datadog_logs__requested_at %}
Timestamp of the api request
{% enddocs %}

{% docs api_raw_datadog_logs__response_at %}
Timestamp of the api response
{% enddocs %}





# stg_api__speedcurve

{% docs stg_api_speedcurve__site_name %}
The site where activity happened, eg "Deel"
{% enddocs %}

{% docs stg_api_speedcurve__speed_index %}
Number of milliseconds it took for content to load
{% enddocs %}

{% docs stg_api_speedcurve__first_contentful_paint %}
Number of milliseconds it took before first text or image becomes visible to users
{% enddocs %}

{% docs stg_api_speedcurve__largest_contentful_paint %}
Number of milliseconds it took before the largest element was visible to users
{% enddocs %}

{% docs stg_api_speedcurve__time_to_interactive %}
Number of milliseconds before the user was able to fully interact with the page
{% enddocs %}

{% docs stg_api_speedcurve__total_blocking_time %}
Number of milliseconds a page was blocked from reacting to user input, like a mouse click
{% enddocs %}

{% docs stg_api_speedcurve__cumulative_layout_shift %}
Measures the layout shifts that occur as users access a page
{% enddocs %}

{% docs stg_api_speedcurve__created_at %}
Time when the session was created
{% enddocs %}

# stg_api__notional_interest_rates

{% docs stg_api__notional_interest_rates__credit_base_rate %}
daily interest rate for credit balances
{% enddocs %}

{% docs stg_api__notional_interest_rates__currency %}
Currency symbol
{% enddocs %}

{% docs stg_api__notional_interest_rates__date %}
date of which interest rate is applicable
{% enddocs %}

{% docs stg_api__notional_interest_rates__debit_base_rate %}
daily interest rate for debit balances
{% enddocs %}

{% docs stg_api__notional_interest_rates__updated_at %}
updated at field
{% enddocs %}
