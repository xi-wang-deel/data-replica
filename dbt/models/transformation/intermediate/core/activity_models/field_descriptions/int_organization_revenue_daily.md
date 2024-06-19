## int_organization_revenue_daily

{% docs int_organization_revenue_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit.
{% enddocs %}

{% docs int_organization_revenue_daily__date %}
Day that the organization's revenue activity occurred, the timestamp for recognition can differ based on the revenue category/stream
{% enddocs %}

{% docs int_organization_revenue_daily__organization_id %}
Deel organization identifier that the revenue activity is attributed to
{% enddocs %}

{% docs int_organization_revenue_daily__saas_revenue_usd %}
Total amount of SAAS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where is_saas = TRUE.
{% enddocs %}

{% docs int_organization_revenue_daily__revenue_usd %}
Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams.
{% enddocs %}

{% docs int_organization_revenue_daily__mrr_usd %}
Monthly Recurring Revenue (MRR) is the money we expect to make from our subscription services each month. It shows our regular income from ongoing subscriptions, excluding one-time fees and variable charges.
{% enddocs %}

{% docs int_organization_revenue_daily__arr_usd %}
Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges. 
{% enddocs %}
