# fact_connectivity_org_monthly_activity

{% docs fact_connectivity_org_monthly_activity %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: API & Strategic Integrations  
**Model description**: This table returns active months of organizations using Connectivity products with one row per organization_id per month.  
One organization can have activity on multiple Connectivity product segments e.g. a Deel-built integration, partner-built integration or Deel API. They will be represented in a single row.
{% enddocs %}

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
Flag whether the organization has active usage of Deel API.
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