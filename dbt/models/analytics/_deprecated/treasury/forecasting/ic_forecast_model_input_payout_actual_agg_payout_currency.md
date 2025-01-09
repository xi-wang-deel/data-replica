## ic_forecast_model_input_payout_actual_agg_payout_currency

{% docs ic_forecast_model_input_payout_actual_agg_payout_currency__unique_key %}
Unique row identifier. Concatenation of agg_column and payout_date.
{% enddocs %}

{% docs ic_forecast_model_input_payout_actual_agg_payout_currency__agg_column %}
Identifier of the targeted entity forecasted. Concatenation of the currency code and the payment method.
{% enddocs %}

{% docs ic_forecast_model_input_payout_actual_agg_payout_currency__sum_one_day_actual_usd %}
Total payout for this given day and agg_column.
{% enddocs %}

{% docs ic_forecast_model_input_payout_actual_agg_payout_currency__payout_date %}
Date of the payout reported.
{% enddocs %}