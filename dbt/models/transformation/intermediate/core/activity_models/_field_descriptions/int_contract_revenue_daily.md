# int_contract_revenue_daily

{% docs int_contract_revenue_daily__unique_key %}
Unique id for a record. A surrogate key created from date, contract, and business unit, and primary product code.
{% enddocs %}

{% docs int_contract_revenue_daily__reporting_date %}
Day that the contract's revenue activity occurred, the timestamp for recognition can differ based on the revenue category/stream
{% enddocs %}

{% docs int_contract_revenue_daily__organization_id %}
Deel organization identifier that the revenue activity is attributed to
{% enddocs %}

{% docs int_contract_revenue_daily__saas_revenue_usd %}
Total amount of SaaS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'.
{% enddocs %}

{% docs int_contract_revenue_daily__saas_revenue_deel_governed_usd %}
Total amount of SaaS revenue for Deel governed revenue streams in USD (e.g. excluding PYSP, PYG). This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'.
{% enddocs %}

{% docs int_contract_revenue_daily__service_revenue_usd %}
Total amount of Service revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where revenue_type = 'Services'.
{% enddocs %}

{% docs int_contract_revenue_daily__recurring_revenue_usd %}
Total amount of Recurring revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where is_recurring is true.
{% enddocs %}

{% docs int_contract_revenue_daily__unrealized_commitment_revenue_usd %}
Total amount of Unrealized Commitment Revenue we receive from our customer, measured in USD. This includes revenue from true-up fees related to SHD, IC, EOR, and GP. 
{% enddocs %}

{% docs int_contract_revenue_daily__revenue_usd %}
Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams.
{% enddocs %}

{% docs int_contract_revenue_daily__arr_usd %}
Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges. 
{% enddocs %}
