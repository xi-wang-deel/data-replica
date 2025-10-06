# ic_forecast_model_input_daily_payin

{% docs ic_forecast_model_input_daily_payin__unique_key %}
Unique row identifier. Surrogate of agg_type, agg_column and created_date.
{% enddocs %}

{% docs ic_forecast_model_input_daily_payin__agg_column %}
Identifier of the targeted entity forecasted.
* if agg_type=financial_account: agg_column is a financial_account_id.
* if agg_type=currency_and_method: agg_column is the concatenation of the currency code and the payment method.
{% enddocs %}

{% docs ic_forecast_model_input_daily_payin__agg_type %}
Type of aggregation for the forecast (one of: financial_account or currency_and_method).
* financial_account: payout forecast computed for each of the financial account.
* currency_and_method: payout forecast computed for each of the currencies and payment method.
{% enddocs %}

{% docs ic_forecast_model_input_daily_payin__sum_payin_usd %}
Sum of payin in USD for this created_date and agg_column.
{% enddocs %}

{% docs ic_forecast_model_input_daily_payin__count_payin_contract %}
Count of contracts paid for this created_date and agg_column.
{% enddocs %}

{% docs ic_forecast_model_input_daily_payin__created_date %}
Creation date of the payin.
{% enddocs %}