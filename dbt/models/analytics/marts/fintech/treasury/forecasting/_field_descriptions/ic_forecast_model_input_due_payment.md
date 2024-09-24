## ic_forecast_model_input_due_payment

{% docs ic_forecast_model_input_due_payment__payment_cycle_id %}
Unique row identifier. For synthetic payment, this id is generated.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__contract_id %}
Contract id linked to this due payment.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__contract_type %}
Type of the contract (one of: pay_as_you_go_time_based,payg_milestones, payg_tasks, ongoing_time_based)
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__contract_type_group %}
Type group of the contract (one of: milestone, payg, fixed)
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__payment_cycle_scale %}
Payment cycle scale of the contract (one of monthly, weekly, biweekly, semimonthly).
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__previous_payout_financial_account_id %}
Financial account id mapped to this payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__estimated_paid_work_last_month_amount_usd %}
Next financial account id that will be used for this payin. Not used for the forecast but only for validation purposes.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__is_due_payment_synthetic %}
Boolean indicating if this record is synthetic or not. Synthetic records are here to give  expected due payment for the future payment cycles.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__payment_due_date %}
Due date of the payment
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__payin_created_month %}
Creation month of the payin.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__payment_due_at %}
Due timestamp of the payment.
{% enddocs %}

{% docs ic_forecast_model_input_due_payment__payin_created_at %}
Creation timestamp of the payin.
{% enddocs %}