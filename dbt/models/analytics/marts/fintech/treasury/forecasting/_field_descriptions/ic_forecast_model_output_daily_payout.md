## ic_forecast_model_output_daily_payout

{% docs ic_forecast_model_output_daily_payout__ic_payout_forecast_id %}
PK - Unique identifier of the forecast, concatenation of the agg_type, agg_column and forecast_date.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__agg_type %}
Type of aggregation for the forecast (one of: financial_account or currency_and_method).
* financial_account: payout forecast computed for each of the financial account.
* currency_and_method: payout forecast computed for each of the currencies and payment method.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__agg_column %}
Identifier of the targeted entity forecasted.
* if agg_type=financial_account: agg_column is a financial_account_id.
* if agg_type=currency_and_method: agg_column is the concatenation of the currency code and the payment method.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__agg_column_display_name %}
Display name for the agg column.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__forecast_local_currency_code %}
Local currency code for the forecast. If financial_account forecast, use the currency from the financial account.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__fx_rate_to_lc %}
Fx rate to convert from USD to LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__fx_rate_used %}
Rationale behind the fx rate used. If date before today: use forecast date otherwise use today's date.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__one_day_forecast_usd %}
Forecasted payout value for this date, agg_type and agg_column in USD. 
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__three_day_forecast_usd %}
Forecasted payout value for this date and the 2 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__one_day_actual_usd %}
Actual payout value for this date, agg_type and agg_column in USD. 
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__three_day_actual_usd %}
Actual payout value for this date and the 2 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__one_day_forecast_lc %}
Forecasted payout value for this date, agg_type and agg_column in LC. 
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__three_day_forecast_lc %}
Forecasted payout value for this date and the 2 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__one_day_actual_lc %}
Actual payout value for this date, agg_type and agg_column in LC. 
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__three_day_actual_lc %}
Actual payout value for this date and the 2 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_three_day_forecast_one_day_actual_usd %}
Buffer recomended for three days forecast in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_three_day_forecast_one_day_actual_lc %}
Buffer recomended for three days forecast in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_one_day_forecast_one_day_actual_usd %}
Buffer recomended for one day forecast in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_one_day_forecast_one_day_actual_lc %}
Buffer recomended for one day forecast in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__forecast_date %}
Date of the forecast.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__saved_at %}
Timestamp at which the forecast was saved in transformation.
{% enddocs %}