## stg_deel_treasury__ic_forecast_model_output_daily_payin_snapshot

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__ic_payin_forecast_snapshot_id %}
PK - Unique identifier of the snapshot. Surrogate of ic_payin_forecast_id and snapshot_saved_date.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__ic_payin_forecast_id %}
Unique identifier of the forecast, concatenation of the agg_type, agg_column, payment_cycle_scale, contract_type, forecast_type, is_eom_peak_heuristic and forecast_date.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__agg_type %}
Type of aggregation for the forecast (one of: financial_account or currency_and_method).
* financial_account: payout forecast computed for each of the financial account.
* currency_and_method: payout forecast computed for each of the currencies and payment method.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__agg_column %}
Identifier of the targeted entity forecasted.
* if agg_type=financial_account: agg_column is a financial_account_id.
* if agg_type=currency_and_method: agg_column is the concatenation of the currency code and the payment method.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__payment_cycle_scale %}
Payment cycle scale for this given record (one of monthly, weekly, biweekly, semimonthly).
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__contract_type %}
Contract type for this given record (one of fixed, payg, milestone).
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__forecast_type %}
Type of forecast for this given record. One of daily (in case of valley forecast) or monthly (in case of peak forecast).
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__forecast_usd %}
Forecasted payin value for this date, agg_type and agg_column, payment_cycle_scale, contract_type, forecast_type, is_eom_peak_heuristic.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__is_eom_peak_heuristic %}
Boolean defining if this forecast is made using the valley or peak logic (true if peak logic applied).
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__forecast_date %}
Date of the forecast.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__train_start_date %}
First date of the data used for this forecast.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__train_end_date %}
End date of the data used for this forecast.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__batch_forecast_start_date %}
Start date of the batch for this forecast. Typically start of the considered month.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__batch_forecast_end_date %}
End date of the batch for this forecast.  Typically end of the considered month.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__snapshot_saved_date %}
Date of the snapshot.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_daily_payin_snapshot__saved_at %}
Timestamp at which the forecast was saved in transformation.
{% enddocs %}