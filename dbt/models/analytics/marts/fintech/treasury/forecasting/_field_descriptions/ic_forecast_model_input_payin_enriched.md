## ic_forecast_model_input_payin_enriched

{% docs ic_forecast_model_input_payin_enriched__transaction_id %}
Unique identifier of the table. Transaction id of the payin.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__contract_id %}
Contract id linked to this payin.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__profile_id %}
Profile id linked to this payin.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__transaction_currency %}
Currency of the payin.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__transaction_subtype %}
Subtype of the transaction (one of: pay_in cross border refund, pay_in deel advance, pay_in funding transaction, pay_in commission microverse, lc_pair advance_in, pay_in refund to contractor, pay_in invoice)
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__contract_type %}
Type of the contract (one of: pay_as_you_go_time_based,payg_milestones, payg_tasks, ongoing_time_based)
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__contract_type_group %}
Type group of the contract (one of: milestone, payg, fixed)
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__payment_cycle_scale %}
Payment cycle scale of the contract (one of monthly, weekly, biweekly, semimonthly).
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__previous_payout_custom_payment_method_and_currency %}
Payment method and currency mapped to this payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__next_payout_custom_payment_method_and_currency %}
Payment method and currency that will be used for this payin. Not used for the forecast but only for validation purposes.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__previous_payout_currency %}
Currency mapped to this payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__next_payout_currency %}
Payout currency that will be used for this payin. Not used for the forecast but only for validation purposes.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__payin_currency %}
Payin currency that will be used for this payin. Not used for the forecast but only for validation purposes.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__previous_payout_financial_account_id %}
Financial account id mapped to this payin considering the previous payout for this given profile.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__next_payout_financial_account_id %}
Next financial account id that will be used for this payin. Not used for the forecast but only for validation purposes.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__amount_usd %}
Amount of the payin transaction in USD.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__paid_work_last_complete_month_amount_usd %}
Amount of paid work reported from last month.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__created_month %}
Creation month of the payin.
{% enddocs %}

{% docs ic_forecast_model_input_payin_enriched__created_at %}
Creation timestamp of the payin.
{% enddocs %}