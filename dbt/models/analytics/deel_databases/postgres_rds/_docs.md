# dim_shareholders

{% docs dim_shareholders_shareholder_id %}
The shareholder unique identifier
{% enddocs %}

{% docs dim_shareholders_identity_profile_id %}
Id of the identity profile
{% enddocs %}

{% docs dim_shareholders_type %}
If the shareholder is an individual or a company
{% enddocs %}

{% docs dim_shareholders_kyc_status %}
Verification status for this shareholder
{% enddocs %}

{% docs dim_shareholders_is_verified %}
Has the shareholder been verified by the fincrime team
{% enddocs %}

{% docs dim_shareholders_is_blocked %}
Has the shareholder been blocked from the platform
{% enddocs %}

{% docs dim_shareholders_profile_created_at %}
The date time the shareholder profile was created
{% enddocs %}











# dim_organization

{% docs dim_organization__max_churn_month %}
Month that most recent churn event was recorded. This does not include the current incomplete month.
{% enddocs %}

{% docs dim_organization__max_discount_ic_end_at %}
The latest discount end date per organization if the organization has an IC pricing discount applied to one of its contracts
{% enddocs %}


{% docs dim_organization__mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month
{% enddocs %}

{% docs dim_organization__mrr_eor %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for EOR contracts.
{% enddocs %}

{% docs dim_organization__mrr_other %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for non-fixed, milestone, payg, shield and EOR contracts. 
{% enddocs %}

{% docs dim_organization__mrr_shield %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for shielded contracts or shield revenue stream.
{% enddocs %}

{% docs dim_organization__last_month_revenue %}
Revenue recorded in the last completed month, including all streams
{% enddocs %}

{% docs dim_organization__last_month_revenue_non_saas %}
Revenue mapped to revenue streams where is_saas is false, and recorded in the last completed month
{% enddocs %}

{% docs dim_organization__last_month_revenue_saas %}
Revenue mapped to revenue streams where is_saas is true, and recorded in the last completed month
{% enddocs %}

{% docs dim_organization__latest_revenue_saas_change %}
Percent (%) change in realized SaaS revenue during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited.
{% enddocs %}

{% docs dim_organization__latest_revenue_change %}
Percent (%) change in realized revenue (all streams) during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited.
{% enddocs %}


{% docs dim_organization__total_arr %}
Annual recurring revenue, a projects of revenue where is_arr is true. We utilize the last completed month and multiply the value by 12.
{% enddocs %}

{% docs dim_organization__total_arr_non_saas %}
Annual recurring revenue where the revenue stream has is_saas as false
{% enddocs %}

{% docs dim_organization__total_arr_saas %}
Annual recurring revenue where the revenue stream has is_saas as true
{% enddocs %}

{% docs dim_organization__total_revenue %}
Total revenue over an organization's existence. Includes all revenues streams
{% enddocs %}

{% docs dim_organization__total_revenue_contractor %}
Total revenue for Contractor Fees revenue category, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_eor %}
Total revenue for EOR revenue category, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_other %}
Total revenue for revenue category outside of EOR, Shield, and Contractor Fees, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_saas %}
Total revenue for revenue steams where is_saas is true, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_shield %}
Total revenue for Shield revenue category, collected through organization's existence
{% enddocs %}

{% docs dim_organization__count_total_contracts_active %}
Total number of active contracts
{% enddocs %}

{% docs dim_organization__count_eor_contracts_active %}
Total number of active contracts, only for EOR contracts
{% enddocs %}

{% docs dim_organization__count_milestone_contracts_active %}
Total number of active contracts, only for milestone contracts
{% enddocs %}

{% docs dim_organization__count_fixed_contracts_active %}
Total number of active contracts, only for ongoing_time_based contracts
{% enddocs %}

{% docs dim_organization__count_payg_contracts_active %}
Total number of active contracts, only for pay_as_you_go_time_based and payg_tasks contracts
{% enddocs %}

{% docs dim_organization__count_shielded_contracts_active %}
Total number of active contracts, only for shielded contracts
{% enddocs %}

{% docs dim_organization__count_gp_contracts_active %}
Total number of active contracts, only for Global Payroll contracts
{% enddocs %}

{% docs dim_organization__count_hris_contracts_active %}
Total number of active contracts, only for HRIS contracts
{% enddocs %}
