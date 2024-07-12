# rpt_mischarged_fees_percentage_pricing

{% docs rpt_compensation_report_monthly__month %}
Analysed month
{% enddocs %}

{% docs rpt_compensation_report_monthly__distinct_contract_count %}
Number of distinct contracts contributing to the compensation in that analysed month
{% enddocs %}

{% docs rpt_compensation_report_monthly__distinct_organization_count %}
Number of distinct organizations contributing to the compensation in that analysed month
{% enddocs %}

{% docs rpt_compensation_report_monthly__avg_compensation_rate_usd %}
Average compensation rate (gross value) in USD. The FX rate used for conversion is the most recent value (current_date)
{% enddocs %}

{% docs rpt_compensation_report_monthly__avg_annualized_compensation_estimated_usdt %}
Average estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale
{% enddocs %}
