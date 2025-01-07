## ic_forecast_model_input_payout_actual_agg

{% docs ic_forecast_model_input_payout_actual_agg__unique_key %}
Unique row identifier. Concatenation of agg_column and payout_date.
{% enddocs %}

{% docs ic_forecast_model_input_payout_actual_agg__agg_column %}
Identifier of the targeted entity forecasted.
* if agg_type=financial_account: agg_column is a financial_account_id.
* if agg_type=currency_and_method: agg_column is the concatenation of the currency code and the payment method.
{% enddocs %}

{% docs ic_forecast_model_input_payout_actual_agg__agg_type %}
Identifier of the targeted entity forecasted.
* if agg_type=financial_account: agg_column is a financial_account_id.
* if agg_type=currency_and_method: agg_column is the concatenation of the currency code and the payment method.
{% enddocs %}

{% docs ic_forecast_model_input_payout_actual_agg__sum_one_day_actual_usd %}
Total payout for this given day and agg_column.
{% enddocs %}

{% docs ic_forecast_model_input_payout_actual_agg__payout_date %}
Date of the payout reported.
{% enddocs %}