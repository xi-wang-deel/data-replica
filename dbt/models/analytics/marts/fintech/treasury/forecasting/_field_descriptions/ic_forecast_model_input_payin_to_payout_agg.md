## ic_forecast_model_input_payin_to_payout_agg

{% docs ic_forecast_model_input_payin_to_payout_agg__unique_key %}
Unique row identifier. Concatenation of agg_column, agg_type, diff_payin_to_payout and pay_in_week_day.
{% enddocs %}

{% docs ic_forecast_model_input_payin_to_payout_agg__agg_column %}
Agg column mapped to this payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_to_payout_agg__agg_type %}
Agg type mapped to this payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_to_payout_agg__diff_day_payin_to_payout %}
Number of days of difference between payin and payout.
{% enddocs %}

{% docs ic_forecast_model_input_payin_to_payout_agg__pct_payout_per_day %}
Percentage of payout compare to payout on this pay_in_week_day + diff_day_payin_to_payout.
{% enddocs %}

{% docs ic_forecast_model_input_payin_to_payout_agg__pay_in_week_day %} 
Week day of the payin.
{% enddocs %}