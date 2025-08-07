# gainsight_organizations

{% docs export_gainsight_organizations__admin_link %}
Link to organization page on Deel Admin website
{% enddocs %}

{% docs export_gainsight_organizations__churn_status %}
String value that represents if an organization has churned
* Values:        
  * Churned - Organization has no SaaS revenue recorded in last 2 months
  * Not Churned - Organization has SaaS revenue recorded in last 2 months
  * NULL - Organization has never generated SaaS revenue
{% enddocs %}

{% docs export_gainsight_organizations__nps_score_last30d %}
NPS score calculated from the ratings received in the last 30 days per organization. The formula is: NPS = % Promoters - % Detractors
{% enddocs %}

{% docs export_gainsight_organizations__nps_num_responses_last30d %}
NPS - number of responses in the last 30 days.
{% enddocs %}

{% docs export_gainsight_organizations__csat_obm_score_last30d %}
CSAT score for OBM calculated from the ratings received in the last 30 days per organization. The formula is: The number of customers who are “very satisfied” (5) or “satisfied” (4) divided by the total number of responses.
{% enddocs %}

{% docs export_gainsight_organizations__csat_obm_num_responses_last30d %}
CSAT score for OBM - number of responses in the last 30 days.
{% enddocs %}

{% docs export_gainsight_organizations__csat_csm_score_last30d %}
CSAT score for CSM calculated from the ratings received in the last 30 days per organization. The formula is: The number of customers who are “very satisfied” (5) or “satisfied” (4) divided by the total number of responses.
{% enddocs %}

{% docs export_gainsight_organizations__csat_csm_num_responses_last30d %}
CSAT score for CSM - number of responses in the last 30 days.
{% enddocs %}

{% docs export_gainsight_organizations__weighted_average_csat_csm_obm_last30d %}
Weighthed average of CSM and OBM CSAT.
{% enddocs %}

{% docs export_gainsight_organizations__csat_l1_support_score_last30d %}
CSAT score for Level 1 Support calculated from the ratings received in the last 30 days per organization. The formula is: The number of customers who are “very satisfied” (5) or “satisfied” (4) divided by the total number of responses.
{% enddocs %}

{% docs export_gainsight_organizations__csat_l1_support_num_responses_last30d %}
CSAT score for Level 1 Support - number of responses in the last 30 days.
{% enddocs %}

{% docs export_gainsight_organizations__csat_l2_support_score_last30d %}
CSAT score for Level 2 Support calculated from the ratings received in the last 30 days per organization. The formula is: The number of customers who are “very satisfied” (5) or “satisfied” (4) divided by the total number of responses.
{% enddocs %}

{% docs export_gainsight_organizations__csat_l2_support_num_responses_last30d %}
CSAT score for Level 2 Support - number of responses in the last 30 days.
{% enddocs %}

{% docs export_gainsight_organizations__weighted_average_csat_l1_l2_last30d %}
Weighthed average of Level 1 and Level 2 Support CSAT.
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_active_created_last6m %}
Total number of active contracts created and started in the past 6 completed months per org
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_payg_no_work %}
Number of payg contracts with no work submitted during current month
{% enddocs %}

{% docs export_gainsight_organizations__count_terminations_eor_requested_last30d %}
The number of terminations requested for EOR contracts made in the last 30 days
{% enddocs %}

{% docs export_gainsight_organizations__count_terminations_ic_requested_last30d %}
The number of terminations requested for IC contracts made in the last 30 days
{% enddocs %}

{% docs export_gainsight_organizations__count_terminations_shield_requested_last30d %}
The number of terminations requested for Shield contracts made in the last 30 days
{% enddocs %}

{% docs export_gainsight_organizations__count_terminations_total_requested_last30d %}
The number of terminations requested for all contracts made in the last 30 days
{% enddocs %}

{% docs export_gainsight_organizations__created_date %}
Date an organization was created in Deel platform
{% enddocs %}

{% docs export_gainsight_organizations__deleted_at %}
Timestamp that the organization was removed from the gainsight organizations output
{% enddocs %}

{% docs export_gainsight_organizations__financial_poc_email %}
Email of the financial point of contact for the organization, pulled from admin / deel_public.organizations table
{% enddocs %}

{% docs export_gainsight_organizations__financial_poc_full_name %}
Name of the financial point of contact for the organization, pulled from admin / deel_public.organizations table
{% enddocs %}

{% docs export_gainsight_organizations__latest_revenue_saas_3m_change %}
Pct % Change difference between the last completed month saas_revenue and previous completed 3 month saas_revenue
{% enddocs %}

{% docs export_gainsight_organizations__latest_revenue_saas_3m_diff %}
Difference between the last completed month saas_revenue and previous completed 3 month saas_revenue in usd
{% enddocs %}

{% docs export_gainsight_organizations__latest_revenue_saas_6m_change %}
Pct % Change difference between the last completed month saas_revenue and previous completed 6 month saas_revenue
{% enddocs %}

{% docs export_gainsight_organizations__latest_revenue_saas_6m_diff %}
Difference between the last completed month saas_revenue and previous completed 6 month saas_revenue in usd
{% enddocs %}

{% docs export_gainsight_organizations__min_integration_date %}
The minimum activated_at for any integration per organisation. Activated_at uses the updated_at when an integration status is "ready".

Note, historical data started collection on Nov 21st 2022.
{% enddocs %}

{% docs export_gainsight_organizations__mrr_contractor %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for fixed, milestone, and payg contracts.
{% enddocs %}

{% docs export_gainsight_organizations__org_age_in_months %}
The age of the organization in months based on current_date and first_payment_date_including_deposits
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_eor_outstanding %}
Total amount in USD for overdue invoices on EOR contracts
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_eor_outstanding_at %}
Earliest due_date across current overdue invoices for EOR contacts
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_eor_outstanding %}
Total number of overdue invoices for EOR contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_days_eor_outstanding %}
Number of days between min_eor_outstanding_start and the current date
{% enddocs %}

{% docs export_gainsight_organizations__updated_at %}
Timestamp that the organization record was last updated
{% enddocs %}

{% docs export_gainsight_organizations__max_contracts_active_eor_in_1m_over_lifetime%}
Maximum EOR contracts a client had in 1 month over their lifetime with Deel.
{% enddocs %}

{% docs export_gainsight_organizations__max_contracts_active_ic_in_1m_over_lifetime%}
Maximum IC contracts a client had in 1 month over their lifetime with Deel.
{% enddocs %}

{% docs export_gainsight_organizations__max_contracts_active_gp_in_1m_over_lifetime%}
Maximum GP contracts a client had in 1 month over their lifetime with Deel.
{% enddocs %}

{% docs export_gainsight_organizations__max_contracts_active_shd_in_1m_over_lifetime%}
Maximum Shield contracts a client had in 1 month over their lifetime with Deel.
{% enddocs %}

{% docs export_gainsight_organizations__max_contracts_active_dhr_in_1m_over_lifetime%}
Maximum DHR contracts a client had in 1 month over their lifetime with Deel.
{% enddocs %}

{% docs export_gainsight_organizations__max_contracts_active_peo_in_1m_over_lifetime%}
Maximum PEO contracts a client had in 1 month over their lifetime with Deel.
{% enddocs %}

{% docs export_gainsight_organizations__max_contracts_active_usp_in_1m_over_lifetime%}
Maximum USP contracts a client had in 1 month over their lifetime with Deel.
{% enddocs %}

{% docs export_gainsight_organizations__max_arr_in_usd_in_1m_over_lifetime %}
The maximum ARR amount a client had in a month over their lifetime with Deel.
{% enddocs %}

{% docs export_gainsight_organizations__max_saas_arr_in_usd_in_1m_over_lifetime %}
The maximum SaaS ARR amount a client had in a month over their lifetime with Deel.
{% enddocs %}

{% docs export_gainsight_organizations__is_deel_engage_activated %}
Deel Engage is considered activated if there is a timestamp in any of its modules (performance, learning, or career).
{% enddocs %}

{% docs gainsight_organizations__is_in_payroll_funding_reminders_list %}
Flag that determines whether or not the organization should be targeted with payroll funding reminders.
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_peo_outstanding %}
Total amount in USD for overdue invoices on PEO contracts
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_peo_outstanding_date %}
Earliest due_date across current overdue invoices for PEO contacts
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_peo_outstanding %}
Total number of overdue invoices for PEO contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_days_peo_outstanding %}
The highest number of days between the due date and current date, pulled from the oldest outstanding invoice.
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_gp_outstanding %}
Total amount in USD for overdue invoices on GP contracts
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_gp_outstanding_date %}
Earliest due_date across current overdue invoices for GP contacts
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_gp_outstanding %}
Total number of overdue invoices for GP contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_days_gp_outstanding %}
The highest number of days between the due date and current date, pulled from the oldest outstanding invoice.
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_ic_outstanding %}
Total amount in USD for overdue invoices on IC contracts
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_ic_outstanding_date %}
Earliest due_date across current overdue invoices for IC contacts
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_ic_outstanding %}
Total number of overdue invoices for IC contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_days_ic_outstanding %}
The highest number of days between the due date and current date, pulled from the oldest outstanding invoice.
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_gp_pending %}
Total amount in USD for pending invoices on GP contracts. That does not include outstanding invoices with status = pending.
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_gp_pending_date %}
Earliest issued_at across current pending invoices for GP contacts. That does not include outstanding invoices with status = pending.
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_gp_pending  %}
Total number of pending invoices for GP contracts. That does not include outstanding invoices with status = pending.
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_ic_pending %}
Total amount in USD for pending invoices on IC contracts. That does not include outstanding invoices with status = pending.
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_ic_pending_date %}
Earliest issued_at across current pending invoices for IC contacts. That does not include outstanding invoices with status = pending.
{% enddocs %}

{% docs export_gainsight_organizations__first_expected_payroll_funding_date %}
Earliest expected payroll funding date for the organization.
{% enddocs %}

{% docs export_gainsight_organizations__next_expected_payroll_funding_date %}
Next expected payroll funding date for the organization.
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_ic_pending  %}
Total number of pending invoices for IC contracts. That does not include outstanding invoices with status = pending.
{% enddocs %}

{% docs export_gainsight_organizations__deel_it_arr_saas  %}
ARR SaaS revenue from Deel IT. Only reflecting revenue values from the previous month.
{% enddocs %}

{% docs export_gainsight_organizations__total_arr_saas_without_deel_it  %}
Total ARR SaaS revenue minus ARR SaaS revenue from Deel IT. Only reflecting revenue values from the previous month.
{% enddocs %}

{% docs export_gainsight_organizations__count_days_ic_pending %}
The highest number of days between the issued and current date, pulled from the oldest pending invoice.
{% enddocs %}

{% docs export_gainsight_organizations__count_days_gp_pending %}
The highest number of days between the issued and current date, pulled from the oldest pending invoice.
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_usp_outstanding %}
Total amount in USD for overdue invoices on USP contracts
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_usp_outstanding_date %}
Earliest due_date across current overdue invoices for USP contacts
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_usp_outstanding %}
Total number of overdue invoices for USP contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_days_usp_outstanding %}
The highest number of days between the due date and current date, pulled from the oldest outstanding invoice.
{% enddocs %}

{% docs gainsight_organizations__total_reporting_tool_usage %}
The total number of times the Reporting Tool was used (Total Dashboard Usage + Total Custom Data Report Usage) in the last month.
{% enddocs %}

{% docs gainsight_organizations__is_mdm_enabled %}
Organizations with at least 1 security product: mdm.
{% enddocs %}

{% docs gainsight_organizations__is_host_agent_enabled %}
Organizations with at least 1 security product: host agent.
{% enddocs %}

{% docs gainsight_organizations__total_dlm_enrolled_items %}
Number of DLM enrolled items per organization.
{% enddocs %}

{% docs gainsight_organizations__is_sgp %}
Boolean flag to identify if the clients are sgp.
The clients for which we will do payroll processing for but the front end is still SGP or the clients that have fully migrated on to Deel or the clients that include the sgp payment tag.
{% enddocs %}

{% docs gainsight_organizations__deel_it_churn_status %}
Flag that indicates whether an organization churned from the 'it' product (deel_it) based on the products_churning_end_of_month signal.
If the organization churned in any month, it's labeled 'Churned'; otherwise, 'Not churned'.
{% enddocs %}

{% docs gainsight_organizations__gsc_churn_reason %}
Main churn reason. Retrieved from GSC project after workbench task created to reach out to POCs to obtain this information.
{% enddocs %}

{% docs gainsight_organizations__gsc_churn_sub_reason %}
Additional detail for churn reason. Retrieved from GSC project after workbench task created to reach out to POCs to obtain this information.
{% enddocs %}

{% docs gainsight_organizations__count_active_non_pwac %}
Count of distinct hris contracts that don't have is_app_experience_lightweight. 
{% enddocs %}

{% docs gainsight_organizations__count_active_pwac %}
Count of distinct hris contracts that have is_app_experience_lightweight. 
{% enddocs %}

{% docs gainsight_organizations__has_byod %}
Boolean from byod activation fee (if not null then has_byod is true)
{% enddocs %}

{% docs gainsight_organizations__has_deel_it_policies_outside_default %}
Boolean to flag if they have created IT policies outside of default. Logic is true if the number of paid seats is bigger than 1.
{% enddocs %}

{% docs gainsight_organizations__count_deel_it_overdue_invoices %}
Total number of overdue invoices for deel IT contracts
{% enddocs %}

{% docs gainsight_organizations__hofy_admin_link %}
Link to admin in hofy, formed by url + hofy_uuid
{% enddocs %}

{% docs gainsight_organizations__auto_renewal_or_end_date %}
Coalesce between renewal opt out date or end date. Renewal opt out date is the last date at which the client can give notice not to renew if the order form has auto renewal. End date is just the end date of the contract. Since an organization can have multiple contracts, this shows the earliest one.
{% enddocs %}