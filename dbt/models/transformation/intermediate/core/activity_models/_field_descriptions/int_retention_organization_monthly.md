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
