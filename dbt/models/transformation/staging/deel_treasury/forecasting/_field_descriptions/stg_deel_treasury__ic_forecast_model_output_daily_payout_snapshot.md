## stg_deel_treasury__ic_forecast_model_output_daily_payout_snapshot

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__ic_payout_forecast_snapshot_id %}
PK - Unique identifier of the snapshot. Surrogate of ic_payout_forecast_id and snapshot_saved_date.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__ic_payout_forecast_id %}
Unique identifier of the forecast, concatenation of the agg_type, agg_column and forecast_date.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__agg_type %}
Type of aggregation for the forecast (one of: financial_account or currency_and_method).
* financial_account: payout forecast computed for each of the financial account.
* currency_and_method: payout forecast computed for each of the currencies and payment method.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__agg_column %}
Identifier of the targeted entity forecasted.
* if agg_type=financial_account: agg_column is a financial_account_id.
* if agg_type=currency_and_method: agg_column is the concatenation of the currency code and the payment method.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__one_day_forecast_usd %}
Forecasted payout value for this date, agg_type and agg_column. 
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__three_day_forecast_usd %}
Forecasted payout value for this date and the 2 next days, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__one_day_actual_usd %}
Actual payout value for this date, agg_type and agg_column. 
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__three_day_actual_usd %}
Actual payout value for this date and the 2 next days, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__forecast_date %}
Date of the forecast.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__snapshot_saved_date %}
Date of the snapshot.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payout_snapshot__saved_at %}
Timestamp at which the forecast was saved in transformation.
{% enddocs %}