## ic_forecast_model_input_payment_cycle_enriched

{% docs ic_forecast_model_input_payment_cycle_enriched__payment_cycle_id %}
Unique row identifier. 
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__contract_id %}
Unique id of the contract
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__payment_cycle_scale %}
Frequency of compensation payments
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__cycle_end_type %}
Day of week(1-7)|month(1-31) for payment depends on cycle scale, used in payment cycles dates calculation
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__first_cycle_day %}
Day of week(1-7)|month(1-31) for payment depends on cycle scale, used in payment cycles dates calculation
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__second_cycle_day %}
Day of month(1-31) for second payment in "semimonthly" cycle scale used in cycles dates calculation
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__payment_due_days %}
Amount of days(0-90) after cycleEndDay to release money for contractor
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__status %}
Status of the payment cycle. One of: active, completed, upcoming.
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__is_pay_before_weekends %}
Boolean indicating if the payment is due on the weekend, pay on Friday.
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__start_at %}
Timestamp at which the payment cycle starts.
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__end_at %}
Timestamp at which the payment cycle ends.
{% enddocs %}

{% docs ic_forecast_model_input_payment_cycle_enriched__due_at %}
Timestamp at which the payment is due.
{% enddocs %}