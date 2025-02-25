## fact_organization_product_monthly

{% docs fact_organization_product_monthly__unique_key %}
Unique id for a record. A surrogate key created from date (month), organization, and business unit, and primary product code.
{% enddocs %}

{% docs fact_organization_product_monthly__date %}
Month that the organization's activity occurred. We leverage multiple activity tables in building this final output, time based dimensionality may be specific to the metric included.
{% enddocs %}

{% docs fact_organization_product_monthly__is_organization_active_monthly %}
Returns TRUE if an organization had either saas_revenue, service_revenue, or contracts_active above 0 in a given month
{% enddocs %}

{% docs fact_organization_product_monthly__is_organization_generating_revenue_monthly %}
Returns TRUE if an organization had at least one contract contributing revenue in a given month
{% enddocs %}

{% docs fact_organization_product_monthly__is_organization_new %}
Returns TRUE if an organization was flagged as new logo in a given month by Organization Lifecycle Status
{% enddocs %}

{% docs fact_organization_product_monthly__is_organization_cross_sell %}
Returns TRUE if an organization was flagged as cross sell in a given month by Organization Lifecycle Status
{% enddocs %}

{% docs fact_organization_product_monthly__new_logo_revenue_usd %}
All Revenue when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue
{% enddocs %}

{% docs fact_organization_product_monthly__cross_sell_revenue_usd %}
All Revenue when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product
{% enddocs %}

{% docs fact_organization_product_monthly__existing_business_revenue_usd %}
All Revenue when Organization Lifecycle Status is Existing Business. Existing Business is all revenue not considered New Logo or Cross-Sell, meaning the primary product had SaaS Revenue within the last 6 months
{% enddocs %}

{% docs fact_organization_product_monthly__existing_business_revenue_usd_mom %}
Month-over-Month change in Existing Business Revenue USD
{% enddocs %}

{% docs fact_organization_product_monthly__new_logo_saas_revenue_usd, %}
SaaS Revenue when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue
{% enddocs %}

{% docs fact_organization_product_monthly__cross_sell_saas_revenue_usd %}
SaaS Revenue when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product
{% enddocs %}

{% docs fact_organization_product_monthly__existing_business_saas_revenue_usd %}
SaaS Revenue when Organization Lifecycle Status is Existing Business. Existing Business is all revenue not considered New Logo or Cross-Sell, meaning the primary product had SaaS Revenue within the last 6 months
{% enddocs %}

{% docs fact_organization_product_monthly__existing_business_saas_revenue_usd_mom %}
Month-over-Month change in Existing Business SaaS Revenue USD
{% enddocs %}

{% docs fact_organization_product_monthly__count_active_hris_profiles %}
Number of hris profiles with an active contract on the given month 
{% enddocs %}
