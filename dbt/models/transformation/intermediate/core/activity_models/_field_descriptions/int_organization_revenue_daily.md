## int_organization_revenue_daily

{% docs int_organization_revenue_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_revenue_daily__reporting_date %}
Day that the organization's revenue activity occurred, the timestamp for recognition can differ based on the revenue category/stream
{% enddocs %}

{% docs int_organization_revenue_daily__is_organization_generating_saas_service_revenue_daily %}
Returns TRUE is the organization has generated SaaS or Service revenues above 0 dollars in a given day
{% enddocs %}
