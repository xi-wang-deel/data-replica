# int_retention_organization_product_monthly

{% docs int_retention_organization_product_monthly__unique_key %}
This is a unique md5 hash on month, organization id, business unit and primary product.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_churning_end_of_month %}
The number of products which are churning at the end of the reporting month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_churning_end_of_month_orgs_above_500_usd %}
The number of products which are churning at the end of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_active_start_of_month %}
The number of products which are active at the start of the reporting month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_active_start_of_month_orgs_above_500_usd %}
The number of products which are active at the start of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_churned_end_of_month_after_active_12m %}
The number of products lost in the last 12 months.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_churned_end_of_month_after_active_12m_orgs_above_500_usd %}
The number of products lost in the last 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_active_12m %}
The number of products which were active 12 months before the reporting month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_active_12m_orgs_above_500_usd %}
The number of products which were active 12 months before the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_churned_in_next_12m %}
The number of products which are churning at the end of the reporting month and remain churned in the next 12 months. 
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_churned_in_next_12m_orgs_above_500_usd %}
The number of products which are churning at the end of the reporting month and remain churned in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_won_back_in_next_12m %}
The number of products which are churning at the end of the reporting month and are won back in the next 12 months.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_won_back_in_next_12m_orgs_above_500_usd %}
The number of products which are churning at the end of the reporting month and are won back in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_new_business_mom %}
Number of products per organization categorized as new business this month, based on having SaaS revenue for the first time. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_flat_mom %}
Number of products per organization with stable (flat) SaaS revenue this month, indicating no growth or decline in revenue. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_price_up_mom %}
Number of products per organization with increased SaaS revenue this month. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_price_down_mom %}
Number of products per organization with decreased SaaS revenue this month. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_at_risk_mom %}
Number of products per organization marked as at risk this month. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_return_mom %}
Number of products per organization that returned to active SaaS this month after previously being at risk. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_churn_mom %}
Number of products per organization that churned this month, indicating 2 months without SaaS revenue. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_product_monthly__products_win_back_mom %}
Number of products per organization that were won back this month after previously being churned. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__prev_saas_revenue_usd_1mth %}
Previous month’s SaaS revenue (USD), lagged by one month per organization, business_unit and primary_product_code.
{% enddocs %}
