# int_opportunity_decided_region_product_organization_monthly
{% docs int_opportunity_decided_region_product_organization_monthly__unique_key %}
Surrogate key made up of reporting_month, organization_id, region, sub_region, segment, business_unit, primary_product_code.
This is needed for testing uniqueness as the model is on organization level, but no_organization_attributed is split between
region, segment, product attributed
{% enddocs %}

{% docs int_opportunity_decided_region_product_organization_monthly__unique_key_w_org %}
Surrogate key made up of reporting_month, organization_id, business_unit, primary_product_code. Used for joining to 
fact_organization_product_monthly
{% enddocs %}

{% docs int_opportunity_decided_region_product_organization_monthly__unique_key_wo_org %}
Surrogate key made up of reporting_month, region, sub_region, segment, business_unit, primary_product_code. Used for joining
to int_gtm_region_product_monthly
{% enddocs %}
