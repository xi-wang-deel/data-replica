## fact_organization_daily

{% docs fact_organization_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code.
{% enddocs %}

{% docs fact_organization_daily__date %}
Day that the organization's activity occurred. We leverage multiple activity tables in building this final output, time based dimensionality may be specific to the metric included.
{% enddocs %}

{% docs fact_organization_daily__account_owner_id %}
Returns the account owner assigned to organization. This is sourced from Salesforce and relies on the assignment in a given month, coalescing with the first assigned owner. If both values are NULL, we add a value for no_owner_attributed.
{% enddocs %}

{% docs fact_organization_daily__is_organization_active_daily %}
Returns TRUE is an organization has either saas_revenue, service_revenue, or contracts_active above that value of 0 on a given day.
{% enddocs %}
