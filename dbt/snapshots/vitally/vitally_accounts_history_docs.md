{% docs vitally_accounts_history__organization_id %}
Organization ID in Deel platform.
{% enddocs %}

{% docs vitally_accounts_history__sf_account_id %}
Salesforce account ID (coming from accounts object).
{% enddocs %}

{% docs vitally_accounts_history__admin_link %}
Concatenated link to access admin organization profile directly.
{% enddocs %}

{% docs vitally_accounts_history__last_login %}
Timestamp for the most recent login to admin across clients at an organization.
{% enddocs %}

{% docs vitally_accounts_history__created_date %}
Date an organization was created in Deel platform.
{% enddocs %}

{% docs vitally_accounts_history__first_payment_date %}
Date of the first paid invoice, only considering type PAYMENT.
{% enddocs %}

{% docs vitally_accounts_history__last_payment_date %}
Date of the most recently paid invoice, only considering type PAYMENT.
{% enddocs %}

{% docs vitally_accounts_history__org_age_in_months %}
The age of the organization in months based on current_date and first_payment_date_including_deposits
{% enddocs %}

{% docs vitally_accounts_history__name %}
Organization name in Deel platform.
{% enddocs %}

{% docs vitally_accounts_history__domain %}
Organization domain in Deel platform.
{% enddocs %}

{% docs vitally_accounts_history__billing_country_code %}
Billing country code (from salesforce accounts object).
{% enddocs %}

{% docs vitally_accounts_history__has_early_invoice_processing %}
True/False flag representing if an organization has early invoice processing is enabled.
{% enddocs %}

{% docs vitally_accounts_history__is_auto_billing_enabled %}
True/False flag representing if an organization has an auto billing configuration present.
{% enddocs %}

{% docs vitally_accounts_history__integrations %}
A list aggregation for distinct combinations of integrations and their related status.
{% enddocs %}

{% docs vitally_accounts_history__first_integration_date %}
The minimum activated_at for any integration per organisation. Activated_at uses the updated_at when an integration status is "ready".

Note, historical data started collection on Nov 21st 2022.
{% enddocs %}

{% docs vitally_accounts_history__discount_ic_end_date %}
The latest discount end date per organisation if the organisation has an IC pricing discount applied to one of its contracts.
{% enddocs %}

{% docs vitally_accounts_history__source %}
Lead source from which we acquired this organization (coming from salesforce accounts object).
* Example:
  * Inbound
  * Outbound
  * Referral
  * Other
{% enddocs %}

{% docs vitally_accounts_history__company_segment %}
Segment based on the company size.
*Example:
  * SMB
  * MM
  * ENT
{% enddocs %}

{% docs vitally_accounts_history__sf_account_owner_id %}
Organization's account owner ID (coming from salesforce).
{% enddocs %}

{% docs vitally_accounts_history__sf_account_owner %}
Account owner name.
{% enddocs %}

{% docs vitally_accounts_history__sf_account_owner_email %}
Account owner email.
{% enddocs %}

{% docs vitally_accounts_history__sf_csm_id %}
Organization's CSM ID (coming from salesforce).
{% enddocs %}

{% docs vitally_accounts_history__sf_csm %}
CSM name.
{% enddocs %}

{% docs vitally_accounts_history__sf_csm_email %}
CSM email.
{% enddocs %}

{% docs vitally_accounts_history__financial_poc_full_name %}
Name of the financial point of contact for the organization. Pulled from admin / deel_public.organizations table.
{% enddocs %}

{% docs vitally_accounts_history__financial_poc_email %}
Email of the financial point of contact for the organization. Pulled from admin / deel_public.organizations table.
{% enddocs %}

{% docs vitally_accounts_history__netx_days_until_payment_due %}
This field flags clients who have payment terms enabled on platform & type of terms (Net 15 or Net 30). This will return the count of days until the next payment due.
{% enddocs %}

{% docs vitally_accounts_history__onboarding_check_list_completed_at %}
Date the organization has completed all onboarding steps on the platform.
{% enddocs %}

{% docs vitally_accounts_history__positive_csat_ratings %}
The percentage of positive csat ratings for an organisation. 
A user in a organisation gives a customer satisfaction rating for a Deel product. 
Every 'good' rating is counted towards the organisation overall csat rating. 
i.e. Total 'good' ratings/total ratings tied to an organisation.
{% enddocs %}

{% docs vitally_accounts_history__client_positive_csat_ratings %}
The percentage of positive csat ratings for an organisation specifically by the client. 
The client in the organisation (i.e. category = client) gives a customer satisfaction rating for a Deel product. 
Every 'good' rating is counted towards the organisation overall csat rating. 
i.e. Total 'good' ratings where category = client/total ratings tied to an organisation where category = client
{% enddocs %}

{% docs vitally_accounts_history__last_saas_revenue_date %}
Most recent timestamp of SaaS revenue recorded in the revenue tables.
* Notes:
  * This only includes values where revenue is attributed to a contract ID.
  * This only includes revenue streams where is_saas = true.
{% enddocs %}

{% docs vitally_accounts_history__status %}
String value that represents if an organization has churned.
* Values:
  * Churned - Organization has no SaaS revenue recorded in last 2 months.
  * Not Churned - Organization has SaaS revenue recorded in last 2 months.
  * NULL - Organization has never generated SaaS revenue.
{% enddocs %}

{% docs vitally_accounts_history__latest_saas_change %}
Percent (%) change in realized SaaS revenue during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited.
{% enddocs %}

{% docs vitally_accounts_history__latest_total_rev_change %}
Percent (%) change in realized revenue (all streams) during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited.
{% enddocs %}

{% docs vitally_accounts_history__latest_active_contracts_change %}
Percent (%) change in active contracts between the end of the previous month and the current date.
{% enddocs %}

{% docs vitally_accounts_history__latest_paid_contracts_change %}
Percent (%) change in paid contracts between the previous month and the current month.
{% enddocs %}

{% docs vitally_accounts_history__latest_paid_contracts_diff %}
Difference in number of contracts between the previous month and the current month.
{% enddocs %}

{% docs vitally_accounts_history__last_churn_month %}
Month that most recent churn event was recorded. This does not include the current incomplete month.
{% enddocs %}

{% docs vitally_accounts_history__churn_predicted_probability %}
Probability that an organization is going to churn in an upcoming month.
{% enddocs %}

{% docs vitally_accounts_history__churn_predicted_at %}
Timestamp that the predicted churn probability was recorded in our database.
{% enddocs %}

{% docs vitally_accounts_history__average_ticket_sentiment %}
Average user sentiment of the Zendesk support tickets associated to this organization (client, employees, contractors) 
over the past 3 months.
{% enddocs %}

{% docs vitally_accounts_history__pts_target_first_payment_date %}
Timestamp for the vitally_target_first_payment_date_c present on Salesforce account page.
{% enddocs %}

{% docs vitally_accounts_history__pts_target_achieved %}
True/False flag representing if an organization met target active contracts objective in first pay cycle.
{% enddocs %}

{% docs vitally_accounts_history__pts_target_active_contracts %}
Sum of numeric values from the eors_first_pay_cycle_c, ics_first_pay_cycle_c, and shield_first_pay_cycle_c fields on latest new business opportunity for organization on salesforce.
{% enddocs %}

{% docs vitally_accounts_history__pts_target_active_contracts_complete_total %}
Number of contracts that we both active on and paid for by the pts_target_first_payment_date.
{% enddocs %}

{% docs vitally_accounts_history__pts_target_active_contracts_complete_eor %}
Number of contracts that we both active on and paid for by the pts_target_first_payment_date.
* Only for EOR, excluding shielded contracts
{% enddocs %}

{% docs vitally_accounts_history__pts_target_active_contracts_complete_shield %}
Number of contracts that we both active on and paid for by the pts_target_first_payment_date.
* Only for shielded contracts
{% enddocs %}

{% docs vitally_accounts_history__pts_target_active_contracts_complete_payg %}
Number of contracts that we both active on and paid for by the pts_target_first_payment_date.
* Only for payg, excluding shielded contracts
{% enddocs %}

{% docs vitally_accounts_history__pts_target_active_contracts_complete_milestone %}
Number of contracts that we both active on and paid for by the pts_target_first_payment_date.
* Only for milestone, excluding shielded contracts
{% enddocs %}

{% docs vitally_accounts_history__pts_target_active_contracts_complete_fixed %}
Number of contracts that we both active on and paid for by the pts_target_first_payment_date.
* Only for fixed, excluding shielded contracts
{% enddocs %}

{% docs vitally_accounts_history__pts_target_active_contracts_complete_other %}
Number of contracts that we both active on and paid for by the pts_target_first_payment_date.
* Excluding EOR, milestone, fixed, payg, and shielded contracts
{% enddocs %}

{% docs vitally_accounts_history__pts_pct_achieved %}
Percent of target contracts completed by the target date.
{% enddocs %}

{% docs vitally_accounts_history__count_payg_contracts_no_work %}
Number of payg contracts with no work submitted during current month.
{% enddocs %}

{% docs vitally_accounts_history__count_ic_addressable_terminations %}
Number of IC terminations created in the last completed day. Only counting for addressable terminations (11, 12), and milestone, payg, and fixed contracts.
{% enddocs %}

{% docs vitally_accounts_history__count_of_distinct_products_active %}
Total number of active product types for an organisation
i.e. how many different contract types are they using between EOR, Milestone, Fixed, PAYG, Shield
{% enddocs %}

{% docs vitally_accounts_history__count_total_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
{% enddocs %}

{% docs vitally_accounts_history__count_total_six_month_created_contracts_active %}
Total number of active contracts created and started in the past 6 completed months per org.
{% enddocs %}

{% docs vitally_accounts_history__count_eor_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for EOR contracts
{% enddocs %}

{% docs vitally_accounts_history__count_milestone_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for milestone contracts
{% enddocs %}

{% docs vitally_accounts_history__count_fixed_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for ongoing_time_based contracts
{% enddocs %}

{% docs vitally_accounts_history__count_payg_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for pay_as_you_go_time_based and payg_tasks contracts
{% enddocs %}

{% docs vitally_accounts_history__count_shielded_contracts_active %}
Total number of active contracts in a given month (active = both parties signed, contract status 'in_progress', 'processing_payment', 'waiting_for_client_payment').
* Only for shielded contracts
{% enddocs %}

{% docs vitally_accounts_history__count_new_contracts %}
Total number of contracts from Deel platform in status new.
{% enddocs %}

{% docs vitally_accounts_history__count_waiting_for_client_sign_contracts %}
Total number of contracts from Deel platform in status waiting_for_client_sign.
{% enddocs %}

{% docs vitally_accounts_history__count_waiting_for_contractor_sign_contracts %}
Total number of contracts from Deel platform in status waiting_for_contractor_sign.
{% enddocs %}

{% docs vitally_accounts_history__count_waiting_for_employee_sign_contracts %}
Total number of contracts from Deel platform in status waiting_for_employee_sign.
{% enddocs %}

{% docs vitally_accounts_history__count_countries_five_eor %}
Number of employment countries with 5 or more EOR contracts active.
{% enddocs %}

{% docs vitally_accounts_history__count_countries_three_eor %}
Number of employment countries with 3 or more EOR contracts active.
{% enddocs %}

{% docs vitally_account_history__count_eor_terminations_requested_last30d %}
Number of terminations and resignations for EOR contracts, requested in the last 30 days.
{% enddocs %}

{% docs vitally_account_history__count_ic_terminations_requested_last30d %}
Number of terminations and resignations for IC contracts, requested in the last 30 days. This does not include shielded contract.
{% enddocs %}

{% docs vitally_account_history__count_shield_terminations_requested_last30d %}
Number of terminations and resignations for *shielded* contracts, requested in the last 30 days.
{% enddocs %}

{% docs vitally_account_history__count_total_terminations_requested_last30d %}
Number of terminations and resignations submitted in the last 30 days. This field is a sum of the following three fields:
* count_eor_terminations_requested_last30d
* count_is_terminations_requested_last30d
* count_shield_terminations_requested_last30d
* count_gp_terminations_requested_last30d
{% enddocs %}


{% docs vitally_accounts_history__min_eor_outstanding_start %}
Earliest due_date across current overdue invoices for EOR contacts.
{% enddocs %}

{% docs vitally_accounts_history__count_days_eor_outstanding %}
Number of days between min_eor_outstanding_start and the current date.
{% enddocs %}

{% docs vitally_accounts_history__count_eor_outstanding_invoices %}
Total number of overdue invoices for EOR contracts.
{% enddocs %}

{% docs vitally_accounts_history__total_invoice_amount_usd_eor_outstanding_invoices %}
Total amount in USD for overdue invoices on EOR contracts.
{% enddocs %}

{% docs vitally_accounts_history__min_outstanding_start %}
Earliest due_date across current overdue invoices.
{% enddocs %}

{% docs vitally_accounts_history__count_days_outstanding %}
Number of days between min_outstanding_start and the current date.
{% enddocs %}

{% docs vitally_accounts_history__count_outstanding_invoices %}
Total number of overdue invoices.
{% enddocs %}

{% docs vitally_accounts_history__total_invoice_amount_usd_outstanding_invoices %}
Total overdue amount in USD.
{% enddocs %}

{% docs vitally_accounts_history__min_pending_start %}
Earliest status change to pending of current pending invoices.
{% enddocs %}

{% docs vitally_accounts_history__count_days_pending %}
Number of days between min_pending_start and the current date.
{% enddocs %}

{% docs vitally_accounts_history__count_pending_invoices %}
Total number of pending invoices
{% enddocs %}

{% docs vitally_accounts_history__usd_amount_pending_invoices %}
Total pending amount in USD.
{% enddocs %}

{% docs vitally_accounts_history__min_processing_start %}
Earliest paid_at value for currently processing invoices.
{% enddocs %}

{% docs vitally_accounts_history__count_days_processing %}
Number of days between min_processing_start and the current date.
{% enddocs %}

{% docs vitally_accounts_history__count_processing_invoices %}
Total number of processing invoices.
{% enddocs %}

{% docs vitally_accounts_history__usd_amount_processing_invoices %}
Total processing amount in USD.
{% enddocs %}

{% docs vitally_accounts_history__count_amends_req_sign %}
Number of shielded contracts in amending state, and pending provider signature.
{% enddocs %}

{% docs vitally_accounts_history__amends_req_sign %}
List aggregation of shielded contract OIDs requiring amendment signature.
{% enddocs %}

{% docs vitally_accounts_history__count_contracts_req_sign %}
Number of shielded contracts pending provider signature.
{% enddocs %}

{% docs vitally_accounts_history__contracts_req_sign %}
List aggregation of shielded contract OIDs requiring provider signature.
{% enddocs %}

{% docs vitally_accounts_history__mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month.
{% enddocs %}

{% docs vitally_accounts_history__eor_mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month.
* Only for EOR contracts
{% enddocs %}

{% docs vitally_accounts_history__contractor_mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month.
* Only for fixed, milestone, and payg contracts.
{% enddocs %}

{% docs vitally_accounts_history__shield_mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month.
* Only for shielded contracts or shield revenue stream
{% enddocs %}

{% docs vitally_accounts_history__other_mrr %}
{% enddocs %}

{% docs vitally_accounts_history__last_month_revenue %}
Revenue recorded in the last completed month. Including all streams.
{% enddocs %}

{% docs vitally_accounts_history__last_month_saas_revenue %}
Revenue mapped to revenue streams where is_saas is true, and recorded in the last completed month.
{% enddocs %}

{% docs vitally_accounts_history__latest_saas_revenue_3month_diff %}
Difference between the last completed month saas_revenue and previous completed 3 month saas_revenue in usd
{% enddocs %}

{% docs vitally_accounts_history__latest_saas_revenue_3month_change %}
Pct % Change difference between the last completed month saas_revenue and previous completed 3 month saas_revenue
{% enddocs %}

{% docs vitally_accounts_history__latest_saas_revenue_6month_diff %}
Difference between the last completed month saas_revenue and previous completed 6 month saas_revenue in usd
{% enddocs %}

{% docs vitally_accounts_history__latest_saas_revenue_6month_change %}
Pct % Change difference between the last completed month saas_revenue and previous completed 6 month saas_revenue
{% enddocs %}

{% docs vitally_accounts_history__last_month_non_saas_revenue %}
Revenue mapped to revenue streams where is_saas is false, and recorded in the last completed month.
{% enddocs %}

{% docs vitally_accounts_history__total_revenue %}
Total revenue over an organization's existence. Includes all revenues streams.
{% enddocs %}

{% docs vitally_accounts_history__total_eor_revenue %}
Total revenue for EOR revenue category, collected through organization's existence.
{% enddocs %}

{% docs vitally_accounts_history__total_contractor_revenue %}
Total revenue for Contractor Fees revenue category, collected through organization's existence.
{% enddocs %}

{% docs vitally_accounts_history__total_saas_revenue %}
Total revenue for revenue steams where is_saas is true, collected through organization's existence.
{% enddocs %}

{% docs vitally_accounts_history__total_shield_revenue %}
Total revenue for Shield revenue category, collected through organization's existence.
{% enddocs %}

{% docs vitally_accounts_history__total_other_revenue %}
Total revenue for revenue category outside of EOR, Shield, and Contractor Fees, collected through organization's existence.
{% enddocs %}

{% docs vitally_accounts_history__total_arr %}
Annual recurring revenue, a projects of revenue where is_arr is true. We utilize the last completed month and multiply the value by 12.
{% enddocs %}

{% docs vitally_accounts_history__total_saas_arr %}
Annual recurring revenue where the revenue stream has is_saas as true.
{% enddocs %}

{% docs vitally_accounts_history__total_non_saas_arr %}
Annual recurring revenue where the revenue stream has is_saas as false.
{% enddocs %}

{% docs vitally_accounts_history__updated_at %}
{% enddocs %}
