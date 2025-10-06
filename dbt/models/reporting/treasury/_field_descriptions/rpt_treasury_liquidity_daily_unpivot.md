# rpt_treasury_liquidity_daily_unpivot

{% docs rpt_treasury_liquidity_daily_unpivot__unique_key %}
Unique key for the model, concatenation of date and organization name
{% enddocs %}

{% docs rpt_treasury_liquidity_daily_unpivot__entity_name %}
Entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily_unpivot__amount_usd %}
Amount for this given entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity. 
{% enddocs %}

{% docs rpt_treasury_liquidity_daily_unpivot__amount_with_sign_usd %}
Amount for this given entity name. Is positive if representing holdings, negative if money owed. 
{% enddocs %}

{% docs rpt_treasury_liquidity_daily_unpivot__amount_eod_fx_usd %}
Amount for this given entity name. More details about each entity can be found in the documentation of rpt_treasury_liquidity. Using EOD FX.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily_unpivot__amount_eod_fx_with_sign_usd %}
Amount for this given entity name. Is positive if representing holdings, negative if money owed. Using EOD FX.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily_unpivot__is_month_last_day_or_now %}
Boolean indicating if the date is the last day of month or the last date we have for this month.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily_unpivot__date %}
Date of the reporting
{% enddocs %}