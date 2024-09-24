## ic_forecast_model_input_payin_to_payout

{% docs ic_forecast_model_input_payin_to_payout__unique_key %}
Unique row identifier. Concatenation of previous_payout_financial_account_id, diff_payin_to_payout and pay_in_week_day.
{% enddocs %}

{% docs ic_forecast_model_input_payin_to_payout__previous_payout_financial_account_id %}
Financial account id mapped to this payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_to_payout__diff_day_payin_to_payout %}
Number of days of difference between payin and payout.
{% enddocs %}

{% docs ic_forecast_model_input_payin_to_payout__pct_payout_per_day %}
Percentage of payout compare to payout on this pay_in_week_day + diff_day_payin_to_payout.
{% enddocs %}

{% docs ic_forecast_model_input_payin_to_payout__pay_in_week_day %} 
Week day of the payin.
{% enddocs %}