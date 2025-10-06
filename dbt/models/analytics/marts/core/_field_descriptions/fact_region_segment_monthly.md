# fact_region_segment_monthly

{% docs fact_region_segment_monthly__active_organizations %}
Distinct count of organizations that had either saas_revenue, service_revenue, or contracts_active above 0 in a given month
{% enddocs %}

{% docs fact_region_segment_monthly__rev_contributing_organizations %}
Distinct count of organizations that had at least one contract contributing revenue in a given month
{% enddocs %}

{% docs fact_region_segment_monthly__payable_organizations %}
Distinct count of organizations that had at least one issued invoice in a given month in the paid, pending, processing statuses. This excludes Deposits and Order Forms. 
{% enddocs %}

{% docs fact_region_segment_monthly__new_organizations %}
Distinct count of organizations with their first issued invoice where revenue_type = "SaaS Subscription" in the observed time-frame
{% enddocs %}

{% docs fact_region_segment_monthly__cross_sell_organizations %}
Count of distinct organizations that was flagged as cross sell in a given month by Organization Lifecycle Status
{% enddocs %}

{% docs fact_region_segment_monthly__existing_business_organizations %}
Count of distinct organizations that was flagged as existing business in a given month by Organization Lifecycle Status
{% enddocs %}

