
# int_salesforce_opportunities

{% docs int_salesforce_opportunity_revenue__pipeline_arr_generated %}
The sum of sales' ARR forecasts for all opportunities, regardless of stage (pre-qualification excluded) 
{% enddocs %}

{% docs int_salesforce_opportunity_revenue__pipeline_arr_open %}
The sum of sales' ARR forecasts for opportunities that are not Closed
{% enddocs %}

{% docs int_salesforce_opportunity_revenue__realized_revenue %}
Revenue from the platform attributed to the opportunity. Cannot be higher than the sum of ARR forecast for the 
opportunity  
{% enddocs %}

{% docs int_salesforce_opportunities__estimated_sqo_arr_forecast %}
An estimate of Closed Won ARR based on historical SQO > Closed Won conversion rate (we use dates between 12 months ago 
and 4 months ago) multiplied by total pipeline generated
{% enddocs %}

{% docs deel_marketing_int_salesforce_opportunities__closed_won_date %}
The date an opportunity was Closed Won
{% enddocs %}
