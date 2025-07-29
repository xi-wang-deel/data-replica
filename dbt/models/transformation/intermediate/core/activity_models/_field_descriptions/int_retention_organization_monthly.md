# int_retention_organization_monthly

{% docs int_retention_organization_monthly__unique_key %}
This is a unique md5 hash on month and organization id.
{% enddocs %}

{% docs int_retention_organization_monthly__organization_revenue_status %}
This is an organization status based on SaaS revenue that categorizes organizations monthly into pre-SaaS, new business, existing business, and post-churn.
{% enddocs %}

{% docs int_retention_organization_monthly__saas_revenue_activity_type %}
This field describes the status of an organization's SaaS revenue activity. 
It categorizes organizations monthly based on their SaaS revenue patterns into the following types:

    *Pre-SaaS: The organization hasn't generated any SaaS revenue yet.
    *New Business: The organization has generated its first SaaS revenue.
    *At Risk: The organization has stopped generating SaaS revenue for the first month or is in the first month without revenue and the month is not over yet.
    *Churn: The organization has not generated SaaS revenue for two consecutive months.
    *Churned: The organization has not generated SaaS revenue for more than two months.
    *Flat: The organization's SaaS revenue is the same as the previous month.
    *Price Up: The organization's SaaS revenue has increased compared to the previous month.
    *Price Down: The organization's SaaS revenue has decreased compared to the previous month.
    *Win Back: The organization has returned to generating SaaS revenue after being churned.
    *Return: The organization has returned to generating SaaS revenue after being at risk.
{% enddocs %}

{% docs int_retention_organization_monthly__is_org_under_500_usd %}
A flag for organizations which have not generated more than 500 USD in a signle month (relevant for churn)
{% enddocs %}

{% docs int_retention_organization_monthly__is_active_start_of_month %}
A flag that determines whether or not the organization was active at the beginning of the reporting month.
{% enddocs %}

{% docs int_retention_organization_monthly__is_active_end_of_month %}
A flag that determines whether or not the organization was active at the end of the reporting month.
{% enddocs %}

{% docs int_retention_organization_monthly__saas_revenue_usd_12m %}
SaaS revenue 12 months before the reporting month.
{% enddocs %}

{% docs int_retention_organization_monthly__saas_revenue_usd_0m %}
SaaS revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month
{% enddocs %}

{% docs int_retention_organization_monthly__least_saas_revenue_usd_0m_12m %}
Least SaaS revenue between the reporting month and 12 months before, only for organizations which had revenue 12 months before the reporing month
{% enddocs %}

{% docs int_retention_organization_monthly__revenue_usd_12m %}
Total revenue 12 months before the reporting month.
{% enddocs %}

{% docs int_retention_organization_monthly__revenue_usd_0m %}
Total revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month
{% enddocs %}

{% docs int_retention_organization_monthly__least_revenue_usd_0m_12m %}
Least total revenue between the reporting month and 12 months before, only for organizations which had revenue 12 months before the reporing month
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_churning_end_of_month %}
The number of organizations which are churning at the end of the reporting month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_churning_end_of_month_orgs_above_500_usd %}
The number of organizations which are churning at the end of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_active_start_of_month %}
The number of organizations which are active at the start of the reporting month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_active_start_of_month_orgs_above_500_usd %}
The number of organizations which are active at the start of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_churned_end_of_month_after_active_12m %}
The number of organizations lost in the last 12 months.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd %}
The number of organizations lost in the last 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_active_12m %}
The number of organizations which were active 12 months before the reporting month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_active_12m_orgs_above_500_usd%}
The number of organizations which were active 12 months before the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_churned_in_next_12m %}
The number of organizations which are churning at the end of the reporting month and remain churned in the next 12 months. 
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_churned_in_next_12m_orgs_above_500_usd %}
The number of organizations which are churning at the end of the reporting month and remain churned in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_won_back_in_next_12m %}
The number of organizations which are churning at the end of the reporting month and are won back in the next 12 months.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_won_back_in_next_12m_orgs_above_500_usd %}
The number of organizations which are churning at the end of the reporting month and are won back in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers).
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_new_business_mom %}
Number of organizations categorized as new business this month, based on having SaaS revenue for the first time. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_flat_mom %}
Number of organizations with stable (flat) SaaS revenue this month, indicating no growth or decline in revenue. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_price_up_mom %}
Number of organizations with increased SaaS revenue this month. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_price_down_mom %}
Number of organizations with decreased SaaS revenue this month. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_at_risk_mom %}
Number of organizations marked as at risk this month. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_return_mom %}
Number of organizations that returned to active SaaS this month after previously being at risk. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_churn_mom %}
Number of organizations that churned this month, indicating 2 months without SaaS revenue. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__orgs_win_back_mom %}
Number of organizations that were won back this month after previously being churned. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_expanded_yoy %}
Expanded MRR, reflecting the growth in SaaS revenue from existing customers over the past year. Only applies to organizations generating SaaS Revenue 12 months before the reprting date.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_churned_yoy %}
SaaS revenue lost from organizations/products that churned by the end of this month, based on their revenue 12 months ago. Represents MRR churned year-over-year. Only applies to organizations generating SaaS Revenue 12 months before the reprting date.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_contracted_yoy %}
Contracted MRR, indicating a decrease in SaaS revenue from active organizations/products over the past year. Only applies to organizations generating SaaS Revenue 12 months before the reprting date.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_cross_sell_yoy %}
Added / Cross-Sell MRR, indicating an increase in SaaS revenue due to the addition of a new primary product from active organizations over the past year. Only applies to organizations generating SaaS Revenue 12 months before the reprting date.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_mom %}
Reflects SaaS revenue compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_new_mom %}
MRR gained from new business, reflecting revenue from new SaaS orgs/products compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_expanded_mom %}
MRR expansion among existing customers compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_contracted_mom %}
MRR reduction from current customers compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_at_risk_mom %}
MRR flagged as at risk, indicating revenue from orgs/products at risk compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_returned_mom %}
MRR returned, reflecting revenue from organizations/products that returned to active SaaS this month after previously being at risk. Compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_won_back_mom %}
MRR regained from won-back organizations/products, compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__mrr_churned_mom %}
MRR lost due to organizations/products churned, compared to the previous month.
{% enddocs %}

{% docs int_retention_organization_monthly__is_churning_end_of_month %}
A flag for organizations which are churning in the reporting month (completes their second month without SaaS revenue).
{% enddocs %}

{% docs int_retention_organization_monthly__is_churned_end_of_month %}
A flag for organizations which are already churned in the reporting month (have spent more than 2 months without SaaS revenue).
{% enddocs %}

{% docs int_retention_organization_monthly__num_saas_core_primary_products_0m %}
Number of distinct core SaaS primary core products currently attributed to the organization in the given month (`0m`).
is_core_primary_product defined as not in ('no_primary_product_attributed', 'lp', 'pyg') as per CS vision.
{% enddocs %}

{% docs int_retention_organization_monthly__num_saas_core_primary_products_12m %}
Same definition as num_saas_core_primary_products_0m, but attributed to the organization 12 months prior.
{% enddocs %}

{% docs int_retention_organization_monthly__saas_revenue_core_products_usd_0m %}
Total SaaS revenue in USD from core primary products for the current month (`0m`). 
is_core_primary_product defined as not in ('no_primary_product_attributed', 'lp', 'pyg') as per CS vision.
{% enddocs %}

{% docs int_retention_organization_monthly__saas_revenue_core_products_usd_12m %}
Same definition as saas_revenue_core_products_usd_0m, but attributed to the organization 12 months prior.
{% enddocs %}