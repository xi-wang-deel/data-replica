{% docs vitally_users_history__name %}
User name in Deel platform.
{% enddocs %}

{% docs vitally_users_history__last_saas_revenue_date %}
Most recent timestamp of SaaS revenue recorded in the revenue tables.
* Notes:
  * This only includes values where revenue is attributed to a contract ID.
  * This only includes revenue streams where is_saas = true.
{% enddocs %}

{% docs vitally_users_history__status %}
String value that represents if a profile has churned.
* Values:
  * Churned - Client has no SaaS revenue recorded in last 2 months.
  * Not Churned - Client has SaaS revenue recorded in last 2 months.
  * NULL - Client has never generated SaaS revenue.
{% enddocs %}

{% docs vitally_users_history__csm_rating %}
Latest score submitted by profile.
* For the CSM CSAT rating question on CSAT surveys
{% enddocs %}

{% docs vitally_users_history__obm_rating %}
Latest score submitted by profile.
* For the OBM CSAT rating question on CSAT surveys
{% enddocs %}

{% docs vitally_users_history__oboarding_rating %}
Latest score submitted by profile.
* For the onboarding CSAT rating question on CSAT surveys
{% enddocs %}

{% docs vitally_users_history__team_rating %}
Latest score submitted by profile.
* For the Deel CSAT rating question on CSAT surveys
{% enddocs %}

{% docs vitally_users_history__platform_rating %}
Latest score submitted by profile.
* For the Platform CSAT rating question on CSAT surveys
{% enddocs %}

{% docs vitally_users_history__last_csm_csat_submitted_at %}
Timestamp of the latest submission for a CSM CSAT Survey.
{% enddocs %}

{% docs vitally_users_history__last_obm_csat_submitted_at %}
Timestamp of the latest submission for a OBM CSAT Survey.
{% enddocs %}

{% docs vitally_users_history__last_scale_csat_submitted_at %}
Timestamp of the latest submission for a Scale CSAT Survey.
{% enddocs %}

{% docs vitally_users_history__count_total_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
{% enddocs %}

{% docs vitally_users_history__count_eor_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for EOR contracts
{% enddocs %}

{% docs vitally_users_history__count_milestone_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for milestone contracts
{% enddocs %}

{% docs vitally_users_history__count_fixed_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for ongoing_time_based contracts
{% enddocs %}

{% docs vitally_users_history__count_payg_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for pay_as_you_go_time_based and payg_tasks contracts
{% enddocs %}

{% docs vitally_users_history__count_shielded_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for shielded contracts
{% enddocs %}

{% docs vitally_users_history__count_new_contracts %}
Total number of contracts from Deel platform in status new.
{% enddocs %}

{% docs vitally_users_history__count_waiting_for_client_sign_contracts %}
Total number of contracts from Deel platform in status waiting_for_client_sign.
{% enddocs %}

{% docs vitally_users_history__count_waiting_for_contractor_sign_contracts %}
Total number of contracts from Deel platform in status waiting_for_contractor_sign.
{% enddocs %}

{% docs vitally_users_history__count_waiting_for_employee_sign_contracts %}
Total number of contracts from Deel platform in status waiting_for_employee_sign.
{% enddocs %}

{% docs vitally_users_history__mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month.
{% enddocs %}

{% docs vitally_users_history__eor_mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month.
* Only for EOR contracts
{% enddocs %}

{% docs vitally_users_history__contractor_mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month.
* Only for fixed, milestone, and payg contracts.
{% enddocs %}

{% docs vitally_users_history__shield_mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month.
* Only for shielded contracts or shield revenue stream
{% enddocs %}

{% docs vitally_users_history__other_mrr %}
{% enddocs %}

{% docs vitally_users_history__last_month_revenue %}
Revenue recorded in the last completed month. Including all streams.
{% enddocs %}

{% docs vitally_users_history__last_month_saas_revenue %}
Revenue mapped to revenue streams where is_saas is true, and recorded in the last completed month.
{% enddocs %}

{% docs vitally_users_history__last_month_non_saas_revenue %}
Revenue mapped to revenue streams where is_saas is false, and recorded in the last completed month.
{% enddocs %}

{% docs vitally_users_history__total_revenue %}
Total revenue over a profile's existence. Includes all revenues streams.
{% enddocs %}

{% docs vitally_users_history__total_eor_revenue %}
Total revenue for EOR revenue category, collected through profile's existence.
{% enddocs %}

{% docs vitally_users_history__total_contractor_revenue %}
Total revenue for Contractor Fees revenue category, collected through profile's existence.
{% enddocs %}

{% docs vitally_users_history__total_saas_revenue %}
Total revenue for revenue steams where is_saas is true, collected through profile's existence.
{% enddocs %}

{% docs vitally_users_history__total_shield_revenue %}
Total revenue for Shield revenue category, collected through profile's existence.
{% enddocs %}

{% docs vitally_users_history__total_other_revenue %}
Total revenue for revenue category outside of EOR, Shield, and Contractor Fees, collected through profile's existence.
{% enddocs %}

{% docs vitally_users_history__total_arr %}
Annual recurring revenue, a projects of revenue where is_arr is true. We utilize the last completed month and multiply the value by 12.
{% enddocs %}

{% docs vitally_users_history__total_saas_arr %}
Annual recurring revenue where the revenue stream has is_saas as true.
{% enddocs %}

{% docs vitally_users_history__total_non_saas_arr %}
Annual recurring revenue where the revenue stream has is_saas as false.
{% enddocs %}
