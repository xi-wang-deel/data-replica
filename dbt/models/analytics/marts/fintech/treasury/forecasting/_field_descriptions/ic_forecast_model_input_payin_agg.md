## ic_forecast_model_input_payin_agg

{% docs ic_forecast_model_input_payin_agg__unique_key %}
Unique row identifier. Concatenation of payment_cycle_scale, contract_type_group, agg_column and agg_type.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg__payment_cycle_scale %}
Payment cycle scale for this given record (one of monthly, weekly, biweekly, semimonthly).
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg__contract_type_group %}
Contract type for this given record (one of payg, fixed, milestone).
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg__agg_column %}
Agg column mapped to the payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg__agg_type %}
Agg type mapped to the payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg__sum_amount_usd %}
Total payin amount in USD for this aggregation.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg__count_contract_id %}
Total number of contracts for this aggregation.
{% enddocs %}