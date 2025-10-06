# fact_connectivity_org_monthly_activity

{% docs fact_connectivity_org_monthly_activity__product_name %}
Name of the product being used e.g. `api`, `slack`, `xero`, `bamboohr` etc.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__product_category %}
Category to which the product belongs e.g. `accounting`, `hris`, `expense management`, `api` etc.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__product_segment %}
Segment of the Connectivity product. Can be `Deel-built integration`, `Partner-built integration`, or `Deel API`.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__number_of_products_used %}
Count of the distinct product names used by the organization.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__has_active_api_usage %}
Flag whether the organization has active usage of Deel API. This means the organization is directly or indirectly using API or webhook.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__has_active_deel_integration %}
Flag whether the organization has active usage of a Deel-built integration.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__has_active_partner_integration %}
Flag whether the organization has active usage of a partner-built integration.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__has_active_connectivity_usage %}
Flag whether the organization has active usage of a Connectivity product.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__gmv_usd %}
Total amount of GMV associated with paid and processing invoices.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__gp_integration_gmv_usd %}
Total amount of GMV from the organizations activated a GP integration.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__is_new_client_this_month %}
True if the org’s first invoice due month matches the current activity month.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__is_new_client_last_3m %}
True if the org became a client within the last 3 months relative to the activity month.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__has_ever_activated_accounting_integration %}
True if the org has ever activated at least one accounting integration.
{% enddocs %}

{% docs fact_connectivity_org_monthly_activity__org_first_invoice_due_month %}
Month of the org’s first invoice due date.
{% enddocs %}