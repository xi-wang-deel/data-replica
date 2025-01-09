## ic_forecast_model_input_due_payment_agg_financial_account

{% docs ic_forecast_model_input_due_payment_agg_financial_account__unique_key %}
Unique row identifier. Concatenation of payment_cycle_scale, contract_type_group, previous_payout_financial_account_id, due_payment_reference_date.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment_agg_financial_account__payment_cycle_scale %}
Payment cycle scale for this given record (one of monthly, weekly, biweekly, semimonthly).
{% enddocs %}

{% docs ic_forecast_model_input_due_payment_agg_financial_account__contract_type_group %}
Contract type for this given record (one of payg, fixed, milestone).
{% enddocs %}

{% docs ic_forecast_model_input_due_payment_agg_financial_account__previous_payout_financial_account_id %}
Financial account id mapped to the payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment_agg_financial_account__count_contract_due_next_day %}
Number of contracts where the due payment is for the next day.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment_agg_financial_account__avg_payment_due_next_day %}
Average estimated payment per contract for contracts due the next day.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment_agg_financial_account__due_payment_reference_date %}
Reference date to compute the expected payin from.
{% enddocs %}