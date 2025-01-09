## ic_forecast_model_input_payin_agg_financial_account

{% docs ic_forecast_model_input_payin_agg_financial_account__unique_key %}
Unique row identifier. Concatenation of payment_cycle_scale, contract_type_group, previous_payout_financial_account_id.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_financial_account__payment_cycle_scale %}
Payment cycle scale for this given record (one of monthly, weekly, biweekly, semimonthly).
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_financial_account__contract_type_group %}
Contract type for this given record (one of payg, fixed, milestone).
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_financial_account__previous_payout_financial_account_id %}
Financial account id mapped to the payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_financial_account__sum_amount_usd %}
Total payin amount in USD for this aggregation.
{% enddocs %}

{% docs ic_forecast_model_input_payin_agg_financial_account__count_contract_id %}
Total number of contracts for this aggregation.
{% enddocs %}