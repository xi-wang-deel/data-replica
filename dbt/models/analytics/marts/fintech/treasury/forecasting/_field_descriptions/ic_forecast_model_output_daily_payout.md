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

{% docs ic_forecast_model_output_daily_payout__one_day_actual_usd %}
Actual payout value for this date, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__one_day_forecast_lc %}
Forecasted payout value for this date, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__one_day_actual_lc %}
Actual payout value for this date, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__two_day_forecast_usd %}
Forecasted payout value for this date and the next day, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__two_day_actual_usd %}
Actual payout value for this date and the next day, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__two_day_forecast_lc %}
Forecasted payout value for this date and the next day, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__two_day_actual_lc %}
Actual payout value for this date and the next day, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__three_day_forecast_usd %}
Forecasted payout value for this date and the 2 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__three_day_actual_usd %}
Actual payout value for this date and the 2 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__three_day_forecast_lc %}
Forecasted payout value for this date and the 2 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__three_day_actual_lc %}
Actual payout value for this date and the 2 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__four_day_forecast_usd %}
Forecasted payout value for this date and the 3 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__four_day_actual_usd %}
Actual payout value for this date and the 3 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__four_day_forecast_lc %}
Forecasted payout value for this date and the 3 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__four_day_actual_lc %}
Actual payout value for this date and the 3 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__five_day_forecast_usd %}
Forecasted payout value for this date and the 4 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__five_day_actual_usd %}
Actual payout value for this date and the 4 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__five_day_forecast_lc %}
Forecasted payout value for this date and the 4 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__five_day_actual_lc %}
Actual payout value for this date and the 4 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__six_day_forecast_usd %}
Forecasted payout value for this date and the 5 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__six_day_actual_usd %}
Actual payout value for this date and the 5 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__six_day_forecast_lc %}
Forecasted payout value for this date and the 5 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__six_day_actual_lc %}
Actual payout value for this date and the 5 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__seven_day_forecast_usd %}
Forecasted payout value for this date and the 6 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__seven_day_actual_usd %}
Actual payout value for this date and the 6 next days, agg_type and agg_column in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__seven_day_forecast_lc %}
Forecasted payout value for this date and the 6 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__seven_day_actual_lc %}
Actual payout value for this date and the 6 next days, agg_type and agg_column in LC.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__forecast_date %}
Date of the forecast.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__saved_at %}
Timestamp at which the forecast was saved in transformation.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_one_day_forecast_one_day_actual_usd %}
Recommended buffer for the one-day forecast based on the one-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_two_day_forecast_one_day_actual_usd %}
Recommended buffer for the two-day forecast based on the one-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_two_day_forecast_two_day_actual_usd %}
Recommended buffer for the two-day forecast based on the two-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_three_day_forecast_one_day_actual_usd %}
Recommended buffer for the three-day forecast based on the one-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_three_day_forecast_two_day_actual_usd %}
Recommended buffer for the three-day forecast based on the two-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_three_day_forecast_three_day_actual_usd %}
Recommended buffer for the three-day forecast based on the three-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_four_day_forecast_one_day_actual_usd %}
Recommended buffer for the four-day forecast based on the one-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_four_day_forecast_two_day_actual_usd %}
Recommended buffer for the four-day forecast based on the two-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_four_day_forecast_three_day_actual_usd %}
Recommended buffer for the four-day forecast based on the three-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_four_day_forecast_four_day_actual_usd %}
Recommended buffer for the four-day forecast based on the four-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_five_day_forecast_one_day_actual_usd %}
Recommended buffer for the five-day forecast based on the one-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_five_day_forecast_two_day_actual_usd %}
Recommended buffer for the five-day forecast based on the two-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_five_day_forecast_three_day_actual_usd %}
Recommended buffer for the five-day forecast based on the three-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_five_day_forecast_four_day_actual_usd %}
Recommended buffer for the five-day forecast based on the four-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_five_day_forecast_five_day_actual_usd %}
Recommended buffer for the five-day forecast based on the five-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_six_day_forecast_one_day_actual_usd %}
Recommended buffer for the six-day forecast based on the one-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_six_day_forecast_two_day_actual_usd %}
Recommended buffer for the six-day forecast based on the two-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_six_day_forecast_three_day_actual_usd %}
Recommended buffer for the six-day forecast based on the three-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_six_day_forecast_four_day_actual_usd %}
Recommended buffer for the six-day forecast based on the four-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_six_day_forecast_five_day_actual_usd %}
Recommended buffer for the six-day forecast based on the five-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_six_day_forecast_six_day_actual_usd %}
Recommended buffer for the six-day forecast based on the six-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_seven_day_forecast_one_day_actual_usd %}
Recommended buffer for the seven-day forecast based on the one-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_seven_day_forecast_two_day_actual_usd %}
Recommended buffer for the seven-day forecast based on the two-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_seven_day_forecast_three_day_actual_usd %}
Recommended buffer for the seven-day forecast based on the three-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_seven_day_forecast_four_day_actual_usd %}
Recommended buffer for the seven-day forecast based on the four-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_seven_day_forecast_five_day_actual_usd %}
Recommended buffer for the seven-day forecast based on the five-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_seven_day_forecast_six_day_actual_usd %}
Recommended buffer for the seven-day forecast based on the six-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__buffer_seven_day_forecast_seven_day_actual_usd %}
Recommended buffer for the seven-day forecast based on the seven-day actuals in USD.
{% enddocs %}

{% docs ic_forecast_model_output_daily_payout__manual_adjustment_buffer %}
Percentual buffer added on top of the forecast to prevent from underfunding
{% enddocs %}
