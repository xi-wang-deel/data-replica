# fx_forecast_consolidated

{% docs fx_forecast_consolidated__currency %}
Currency of the forecast.
{% enddocs %}

{% docs fx_forecast_consolidated__direction %}
Direction of the entity reported. Help to know if the money will be a positive or negative impact on the balance.
{% enddocs %}

{% docs fx_forecast_consolidated__fact_amount_usd %}
Fact amount in USD.
{% enddocs %}

{% docs fx_forecast_consolidated__forecast_amount_usd %}
Forecast amount in USD.
{% enddocs %}

{% docs fx_forecast_consolidated__fact_amount_lc %}
Fact amount in LC.
{% enddocs %}

{% docs fx_forecast_consolidated__forecast_amount_lc %}
Forecast amount in LC.
{% enddocs %}

{% docs fx_forecast_consolidated__forecast_type %}
Entity being forecasted.
{% enddocs %}

{% docs fx_forecast_consolidated__forecast_source %}
Source of the forecast: heuristic or machine_learning
{% enddocs %}

{% docs fx_forecast_consolidated__signed_fact_amount_usd %}
Fact amount in USD. If the direction is OUTGOING the value will be negative.
{% enddocs %}

{% docs fx_forecast_consolidated__signed_forecast_amount_usd %}
Forecasted amount in USD. If the direction is OUTGOING the value will be negative.
{% enddocs %}

{% docs fx_forecast_consolidated__signed_fact_amount_lc %}
Fact amount in LC. If the direction is OUTGOING the value will be negative.
{% enddocs %}

{% docs fx_forecast_consolidated__signed_forecast_amount_lc %}
Forecasted amount in LC. If the direction is OUTGOING the value will be negative.
{% enddocs %}

{% docs fx_forecast_consolidated__unique_key %}
PK. Surrogate of currency, direction, forecast_type & forecast_date.
{% enddocs %}

{% docs fx_forecast_consolidated__forecast_date %}
Date of the forecast
{% enddocs %}

{% docs fx_forecast_consolidated__partition_date %}
Snapshot date from the history model
{% enddocs %}

{% docs fx_forecast_consolidated__rolling_forecast_amount_usd %}
Rolling sum for the next X days of forecast amount usd.
{% enddocs %}

{% docs fx_forecast_consolidated__rolling_fact_amount_usd %}
Rolling sum for the next X days of fact amount usd.
{% enddocs %}

{% docs fx_forecast_consolidated__forecast_type_aggregated %}
Forecast type aggregated to fit cash burn allocation
{% enddocs %}
