# int_organization_revenue_daily


{% docs int_organization_revenue_monthly__unique_key %}
Unique id for a record. A surrogate key created from date (month), organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_revenue_monthly__reporting_month %}
Month that the organization's revenue activity occurred
{% enddocs %}

{% docs int_organization_revenue_monthly__contracts_generating_revenue %}
Number of contracts that have revenue attributed in given time period. This accounts for revenue from ALL streams.
{% enddocs %}

{% docs int_organization_revenue_monthly__is_organization_generating_saas_service_revenue_monthly %}
Returns TRUE is the organization has generated SaaS or Service revenues above 0 dollars in a given month
{% enddocs %}
