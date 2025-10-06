# rpt_ic_forecast_input_health_checks

{% docs rpt_ic_forecast_input_health_checks__count_future_records_pc %}
count of records greater than today from ic_forecast_model_input_payment_cycle_enriched
{% enddocs %}

{% docs rpt_ic_forecast_input_health_checks__unique_financial_accounts %}
unique count of financial accounts from ic_forecast_model_input_payin_enriched
{% enddocs %}

{% docs rpt_ic_forecast_input_health_checks__unique_key %}
surrogate key on 'date', 'count_future_records_pc', 'unique_financial_accounts'
{% enddocs %}

{% docs rpt_ic_forecast_input_health_checks__snapshot_date %}
date of incremental snapshot (built daily)
{% enddocs %}
