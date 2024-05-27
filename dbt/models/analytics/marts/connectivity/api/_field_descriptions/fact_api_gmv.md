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
