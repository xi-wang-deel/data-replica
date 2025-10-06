# int_retention_worker_monthly

{% docs int_retention_worker_monthly__unique_key %}
This is a unique key on month, organization_id and hris_profile_id.
{% enddocs %}

{% docs int_retention_worker_monthly__prev_primary_product_code_1mth %}
The primary product code from the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__product_activity_type %}
This field describes the type of product activity for an organization's worker in a given month. The possible activity types are:

    *New Business: The worker has generated its first SaaS revenue.
    *At Risk: The worker has stopped generating SaaS revenue for the first month or is in the first month without revenue and the month is not over yet.
    *Churn: The worker has not generated SaaS revenue for two consecutive months.
    *Churned: The worker has not generated SaaS revenue for more than two months.
    *Flat: The worker's product remains unchanged compared to the previous month.
    *Upgrade: The worker has upgraded to a product with higher weight (e.g., IC to EOR) compared to the previous month.
    *Downgrade: The worker has downgraded to a product with lower weight (e.g., EOR to IC) compared to the previous month.
    *Win Back: The worker's product activity resumed after being marked as churned.
    *Return: The worker's product activity resumed after being at risk.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_expected_mom %}
Number of workers that should be present this month if nothing had changed. Baseline to measure the impact of churn, upgrades, downgrades.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_retained_mom %}
Number of workers that should have continued into this month, if no new, upsell or saved activity occurred. 
{% enddocs %}

{% docs int_retention_worker_monthly__workers_new_business_mom %}
Number of workers categorized as new business this month, based on generating their first SaaS revenue. Compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_flat_mom %}
Number of workers with the same product compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_upgrade_mom %}
Number of workers who upgraded to a product with higher weight (e.g., IC to EOR) this month. Compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_downgrade_mom %}
Number of workers who downgraded to a product with lower weight (e.g., EOR to IC) this month. Compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_at_risk_mom %}
Number of workers marked as at risk this month, based on stopping SaaS revenue generation for the first month. Compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_return_mom %}
Number of workers whose product activity resumed this month after previously being at risk. Compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_churn_mom %}
Number of workers who churned this month, defined as two consecutive months without SaaS revenue. Compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_win_back_mom %}
Number of workers whose product activity resumed this month after previously being marked as churned. Compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__mrr_expected_mom %}
MRR the account should have generated this month if nothing had changed. Baseline to measure the impact of churn, upgrades, downgrades.
{% enddocs %}

{% docs int_retention_worker_monthly__mrr_retained_mom %}
MRR that should have continued into this month, if no new, upsell or saved activity occurred. 
{% enddocs %}

{% docs int_retention_worker_monthly__mrr_new_mom %}
MRR gained from new business, reflecting revenue from new workers compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__mrr_expanded_mom %}
MRR expansion among existing workers, reflecting growth in revenue compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__mrr_contracted_mom %}
MRR reduction from current workers, indicating a decrease in revenue compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__mrr_at_risk_mom %}
MRR flagged as at risk, reflecting revenue from workers at risk of churn compared to the previous month.
{% enddocs %}

{% docs int_retention_worker_monthly__mrr_returned_mom %}
MRR returned, reflecting revenue from workers who returned to active status this month after previously being at risk.
{% enddocs %}

{% docs int_retention_worker_monthly__mrr_won_back_mom %}
MRR regained from workers who were won back.
{% enddocs %}

{% docs int_retention_worker_monthly__mrr_churned_mom %}
MRR lost due to workers who churned.
{% enddocs %}

{% docs int_retention_worker_monthly__num_of_contracts %}
The count of distinct contracts per worker per month, which may involve different products.
{% enddocs %}

{% docs int_retention_worker_monthly__is_churning_end_of_month %}
Returns TRUE for hris profiles that completes their 2nd consecutive month with no SaaS revenue in a given month.
{% enddocs %}

{% docs int_retention_worker_monthly__is_churned_end_of_month %}
Returns TRUE for hris profiles that completes 2 or more consecutive months with no SaaS revenue in a given month.
{% enddocs %}

{% docs int_retention_worker_monthly__is_active_start_of_month %}
Returns TRUE for hris profiles that starts as active in a given month.
{% enddocs %}

{% docs int_retention_worker_monthly__is_active_end_of_month %}
Returns TRUE for hris profiles that are or become active in a given month.
{% enddocs %}

{% docs int_retention_worker_monthly__workers_active_start_of_month %}
The number of workers which are active at the start of the reporting month.
{% enddocs %}
