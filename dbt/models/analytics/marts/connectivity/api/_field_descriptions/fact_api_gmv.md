# fact_api_gmv

{% docs fact_api_gmv__hourly_report_id %}
ID of the timesheet associated with API request, reference to `hourly_report_id`.
{% enddocs %}

{% docs fact_api_gmv__gmv_amount_usd %}
The total transaction value handled by Deel API in USD.
{% enddocs %}

{% docs fact_api_gmv__processed_at %}
Timestamp when the transaction was processed. For activities like creating an off-cycle payment, task or invoice adjustment, it corresponds to the API request time, for GMV of the contracts created via API, it corresponds to the invoice issue time.
{% enddocs %}
