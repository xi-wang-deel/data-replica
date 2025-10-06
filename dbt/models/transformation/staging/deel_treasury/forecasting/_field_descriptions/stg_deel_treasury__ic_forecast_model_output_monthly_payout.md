## stg_deel_treasury__ic_forecast_model_output_monthly_payout

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__unique_key %}
PK - Unique identifier of the monthly forecast, surrogate of the agg_type, agg_column and forecast_month.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__agg_type %}
Type of aggregation for the forecast (one of: financial_account or currency_and_method).
* financial_account: payout forecast computed for each of the financial account.
* currency_and_method: payout forecast computed for each of the currencies and payment method.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__agg_column %}
Identifier of the targeted entity forecasted.
* if agg_type=financial_account: agg_column is a financial_account_id.
* if agg_type=currency_and_method: agg_column is the concatenation of the currency code and the payment method.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__sum_one_day_forecast_usd %} 
Sum of one day forecast for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__sum_one_day_actual_usd %} 
Sum of one day actual for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__sum_one_day_absolute_error_usd %}
Sum of one day absolute error for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_mean_one_day_absolute_percentual_error %}
MAPE on one day forecast this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_min_one_day_percentual_error %}
Lowest daily percentual error on one day forecast for this month, agg_type and agg_column. 
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_p05_one_day_percentual_error %}
Percentile 0.05 daily percentual error on one day forecast for this month, agg_type and agg_column. 
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_p10_one_day_percentual_error %}
Percentile 0.10 daily percentual error on one day forecast for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__min_one_day_error_usd %}
Lowest daily error on one day forecast for this month, agg_type and agg_column. 
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__p05_one_day_error_usd %}
Percentile 0.05 daily error on one day forecast for this month, agg_type and agg_column. 
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__p10_one_day_error_usd %}
Percentile 0.10 daily error on one day forecast for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__sum_three_day_forecast_usd %}
Sum of three days forecast for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__sum_three_day_actual_usd %}
Sum of three days actual for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__sum_three_day_absolute_error_usd %}
Sum of three days absolute error for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_mean_three_day_absolute_percentual_error %}
MAPE on three days forecast this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_min_three_day_percentual_error %}
Lowest daily percentual error on three days forecast for this month, agg_type and agg_column.  
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_p05_three_day_percentual_error %}
Percentile 0.05 daily percentual error on three days forecast for this month, agg_type and agg_column.  
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_p10_three_day_percentual_error %}
Percentile 0.10 daily percentual error on three days forecast for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__min_three_day_error_usd %}
Lowest daily error on three days forecast for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__p05_three_day_error_usd %}
Percentile 0.05 daily error on three days forecast for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__p10_three_day_error_usd %}
Percentile 0.10 daily error on three days forecast for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__last_month_min_one_day_error_usd %}
Lowest daily error on the one day forecast for the last month for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_last_month_min_one_day_percentual_error %}
Lowest percentual error on the one day forecast for the last month for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__last_month_min_three_day_error_usd %}
Lowest daily error on the three days forecast for the last month for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_last_month_min_three_day_percentual_error %}
Lowest percentual error on the three days forecast for the last month for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__last_three_months_min_one_day_error_usd %}
Lowest daily error on the one day forecast for the last three months for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_last_three_months_min_one_day_percentual_error %}
Lowest percentual error on the one day forecast for the last three months for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__last_three_months_min_three_day_error_usd %}
Lowest daily error on the three days forecast for the last three months for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__pct_last_three_months_min_three_day_percentual_error %}
Lowest percentual error on the three days forecast for the last three months for this month, agg_type and agg_column.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__forecast_month %}
Month of the forecast.
{% enddocs %}

{% docs deel_treasury__ic_forecast_model_output_monthly_payout__saved_at %}
Timestamp at which the forecast was saved in transformation.
{% enddocs %}