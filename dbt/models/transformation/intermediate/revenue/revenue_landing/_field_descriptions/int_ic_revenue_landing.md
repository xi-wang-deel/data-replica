# int_ic_revenue_landing

{% docs int_ic_revenue_landing__landing_forecast_month %}
Month we are predicting revenue to land 
{% enddocs %}

{% docs int_ic_revenue_landing__contract_id %}
Contract identifier of a given revenue we are predicting 
{% enddocs %}

{% docs int_ic_revenue_landing__landing_forecasted_at %}
Revenue landing numbers will run in a daily basis in a incremental model 
so we can store and track the past numbers we are predicting. 
This column stores the date this numbers was predicted 
{% enddocs %}

{% docs int_ic_revenue_landing__new_revenue_stream %}
Revenue stream name to be forecasted
{% enddocs %}

{% docs int_ic_revenue_landing__landing_forecast_amount_usd %}
Amount in USD we are predicting for a given product and contract to land in the end of the month for revenues
{% enddocs %}

{% docs int_ic_revenue_landing__realized_revenue_usd %}
Amount in USD of real revenue made in a given month
{% enddocs %}

