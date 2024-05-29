## fact_fx_orders
{% docs treasury_fact_fx_orders__destination_currency_code %}
Destination currency code
{% enddocs %}

{% docs treasury_fact_fx_orders__source_currency_code %}
Source currency code
{% enddocs %}

{% docs treasury_fact_fx_orders__is_fx_tms_executed %}
Checks if FX order was executed using tms. 
Logic: execute_trade_result is not null and creator_type = 'Admin'
{% enddocs %}
