## fact_organization_monthly

{% docs fact_organization_monthly__unique_key %}
Unique id for a record. A surrogate key created from date (month), organization, and business unit, and primary product code.
{% enddocs %}

{% docs fact_organization_monthly__date %}
Month that the organization's activity occurred. We leverage multiple activity tables in building this final output, time based dimensionality may be specific to the metric included.
{% enddocs %}

{% docs fact_organization_monthly__is_organization_active_monthly %}
Returns TRUE if an organization had either saas_revenue, service_revenue, or contracts_active above 0 in a given month
{% enddocs %}

{% docs fact_organization_monthly__is_organization_generating_revenue_monthly %}
Returns TRUE if an organization had at least one contract contributing revenue in a given month
{% enddocs %}

{% docs fact_organization_monthly__sum_features_used %}
sum of all features used in a given month
{% enddocs %}
