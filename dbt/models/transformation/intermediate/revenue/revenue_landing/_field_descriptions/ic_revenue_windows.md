# ic_revenue_windows

{% docs ic_revenue_windows__revenue_in_usd %}
Total of revenue aggregated by month, revenue stream and contract id 
{% enddocs %}

{% docs ic_revenue_windows__has_m0_revenue %}
True if the contract has revenue on the current month, this will be used to calculate 
the cohorts on ic_historic_rates_cohorts
{% enddocs %}

{% docs ic_revenue_windows__has_revenue_before %}
True if the contract produced revenue at any time, this will be used to calculate 
the cohorts on ic_historic_rates_cohorts
{% enddocs %}

{% docs ic_revenue_windows__has_m1_revenue %}
True if the contract produced revenue last month, this will be used to calculate 
the cohorts on ic_historic_rates_cohorts
{% enddocs %}

{% docs ic_revenue_windows__has_m2_revenue %}
True if the contract produced revenue two months ago, this will be used to calculate 
the cohorts on ic_historic_rates_cohorts
{% enddocs %}

{% docs ic_revenue_windows__has_m3_revenue %}
True if the contract produced revenue three months ago, this will be used to calculate 
the cohorts on ic_historic_rates_cohorts
{% enddocs %}
