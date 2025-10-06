## ic_forecast_model_input_payin_agg_payment_method_and_currency

{% docs ic_forecast_model_input_payin_agg_payment_method_and_currency__unique_key %}
Unique row identifier. Concatenation of payment_cycle_scale, contract_type_group, previous_payout_custom_payment_method_and_currency.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_payment_method_and_currency__payment_cycle_scale %}
Payment cycle scale for this given record (one of monthly, weekly, biweekly, semimonthly).
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_payment_method_and_currency__contract_type_group %}
Contract type for this given record (one of payg, fixed, milestone).
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_payment_method_and_currency__previous_payout_custom_payment_method_and_currency %}
Payment method and currency mapped to the payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_payment_method_and_currency__sum_amount_usd %}
Total payin amount in USD for this aggregation.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_payment_method_and_currency__count_contract_id %}
Total number of contracts for this aggregation.
{% enddocs %}