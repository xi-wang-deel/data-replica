{% docs export_gainsight_profiles__count_days_eor_outstanding %}
Number of days between min_eor_outstanding_start and current date
{% enddocs %}

{% docs export_gainsight_profiles__count_days_outstanding %}
Count of days between min_outstanding_start and current date
{% enddocs %}

{% docs export_gainsight_profiles__count_days_pending %}
Number of days between min_pending_start and current date
{% enddocs %}

{% docs export_gainsight_profiles__count_days_processing %}
Number of days between min_processing_start and current date
{% enddocs %}

{% docs export_gainsight_profiles__count_invoices_eor_outstanding %}
Total number of overdue invoices for EOR contracts
{% enddocs %}

{% docs export_gainsight_profiles__count_invoices_outstanding %}
Total number of overdue invoices
{% enddocs %}

{% docs export_gainsight_profiles__count_invoices_pending %}
Total number of pending invoices
{% enddocs %}

{% docs export_gainsight_profiles__count_invoices_processing %}
Total number of processing invoices
{% enddocs %}

{% docs export_gainsight_profiles__country_code %}
User country code
{% enddocs %}

{% docs export_gainsight_profiles__created_at %}
Date when user was created on Deel platform
{% enddocs %}

{% docs export_gainsight_profiles__deleted_at %}
Timestamp that the profile was removed from the gainsight profile output
{% enddocs %}

{% docs export_gainsight_profiles__domain %}
User domain in Deel platform
{% enddocs %}

{% docs export_gainsight_profiles__domain_type %}
Type of domain (private / professional)
{% enddocs %}

{% docs export_gainsight_profiles__email %}
User email in Deel platform
* This can be the contractor or client
{% enddocs %}

{% docs export_gainsight_profiles__first_name %}
First name of the profile
{% enddocs %}

{% docs export_gainsight_profiles__last_name %}
Last name of the profile 
{% enddocs %}

{% docs export_gainsight_profiles__last_sf_contact_id %}
Salesforce user ID (coming from users object)
{% enddocs %}

{% docs export_gainsight_profiles__max_invoice_paid_at %}
Date of the most recently paid invoice, only considering type PAYMENT
{% enddocs %}

{% docs export_gainsight_profiles__max_login_at %}
Timestamp for last login to admin
{% enddocs %}

{% docs export_gainsight_profiles__min_invoice_eor_outstanding_at %}
Earliest due_date across current overdue invoice for EOR contacts
{% enddocs %}

{% docs export_gainsight_profiles__min_invoice_outstanding_at %}
Earliest due_date across current overdue invoice
{% enddocs %}

{% docs export_gainsight_profiles__min_invoice_pending_at %}
Earliest status change to pending of current pending invoices
{% enddocs %}

{% docs export_gainsight_profiles__min_invoice_processing_at %}
Earliest paid_at timestamp for currently processing invoices
{% enddocs %}

{% docs export_gainsight_profiles__organization_id %}
Foreign key to vitally accounts. This is the organization ID
{% enddocs %}

{% docs export_gainsight_profiles__organization_name %}
Organization name in Deel platform
{% enddocs %}

{% docs export_gainsight_profiles__profile_id %}
User ID in Deel platform
{% enddocs %}

{% docs export_gainsight_profiles__profile_key %}
Unique identifier for profile, org, and profile_type combination
{% enddocs %}

{% docs export_gainsight_profiles__profile_type %}
Type of user in Deel platform (Client / contractor contractor can be IC or employee)
{% enddocs %}

{% docs export_gainsight_profiles__total_amount_usd_invoices_eor_outstanding %}
Total overdue amount in USD for EOR contracts
{% enddocs %}

{% docs export_gainsight_profiles__total_amount_usd_invoices_outstanding %}
Total overdue amount in USD
{% enddocs %}

{% docs export_gainsight_profiles__total_amount_usd_invoices_pending %}
Total pending amount in USD
{% enddocs %}

{% docs export_gainsight_profiles__total_amount_usd_invoices_processing %}
Total processing amount in USD
{% enddocs %}

{% docs export_gainsight_profiles__updated_at %}
Timestamp that profile record was last updated
{% enddocs %}













{% docs export_gainsight_organizations__admin_link %}
Link to organization page on Deel Admin website
{% enddocs %}

{% docs export_gainsight_organizations__average_ticket_sentiment %}
Average user sentiment of the Zendesk support tickets associated to this organization (client contractors) over the past 3 months
{% enddocs %}

{% docs export_gainsight_organizations__churn_predicted_at %}
Timestamp that the predicted churn probability was recorded in our database
{% enddocs %}

{% docs export_gainsight_organizations__churn_predicted_probability %}
Probability that an organization is going to churn in an upcoming month
{% enddocs %}

{% docs export_gainsight_organizations__churn_status %}
String value that represents if an organization has churned
* Values:        
  * Churned - Organization has no SaaS revenue recorded in last 2 months
  * Not Churned - Organization has SaaS revenue recorded in last 2 months
  * NULL - Organization has never generated SaaS revenue
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_active_created_last6m %}
Total number of active contracts created and started in the past 6 completed months per org
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_active_eor %}
Total number of active contracts in a given month, only for EOR contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_active_fixed %}
Total number of active contracts in a given month, only for ongoing_time_based contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_active_milestone %}
"Total number of active contracts in a given month, only for milestone contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_active_payg %}
Total number of active contracts in a given month, only for pay_as_you_go_time_based and payg_tasks contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_active_shield %}
Total number of active contracts in a given month, only for shielded contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_active_total %}
Total number of active contracts in a given month
{% enddocs %}

{% docs export_gainsight_organizations__count_contracts_payg_no_work %}
Number of payg contracts with no work submitted during current month
{% enddocs %}

{% docs export_gainsight_organizations__count_days_eor_outstanding %}
Number of days between min_eor_outstanding_start and the current date
{% enddocs %}

{% docs export_gainsight_organizations__count_days_outstanding %}
Number of days between min_outstanding_start and the current date
{% enddocs %}

{% docs export_gainsight_organizations__count_days_pending %}
Number of days between min_pending_start and the current date
{% enddocs %}

{% docs export_gainsight_organizations__count_days_processing %}
Number of days between min_processing_start and the current date
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_eor_outstanding %}
Total number of overdue invoices for EOR contracts
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_outstanding %}
Total number of overdue invoices
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_pending %}
Total number of pending invoices
{% enddocs %}

{% docs export_gainsight_organizations__count_invoices_processing %}
Total number of processing invoices
{% enddocs %}

{% docs export_gainsight_organizations__count_netx_days_until_payment_due %}
This field flags clients who have payment terms enabled on platform & type of terms (Net 15 or Net 30). This will return the count of days until the next payment due.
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

{% docs export_gainsight_organizations__domain %}
Organization domain in Deel platform
{% enddocs %}

{% docs export_gainsight_organizations__financial_poc_email %}
Email of the financial point of contact for the organization, pulled from admin / deel_public.organizations table
{% enddocs %}

{% docs export_gainsight_organizations__financial_poc_full_name %}
Name of the financial point of contact for the organization, pulled from admin / deel_public.organizations table
{% enddocs %}

{% docs export_gainsight_organizations__has_early_invoice_processing %}
True/False flag representing if an organization has early invoice processing is enabled
{% enddocs %}

{% docs export_gainsight_organizations__last_month_revenue %}
Revenue recorded in the last completed month, including all streams
{% enddocs %}

{% docs export_gainsight_organizations__last_month_revenue_non_saas %}
Revenue mapped to revenue streams where is_saas is false, and recorded in the last completed month
{% enddocs %}

{% docs export_gainsight_organizations__last_month_revenue_saas %}
Revenue mapped to revenue streams where is_saas is true, and recorded in the last completed month
{% enddocs %}

{% docs export_gainsight_organizations__latest_revenue_change %}
Percent (%) change in realized revenue (all streams) during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited.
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

{% docs export_gainsight_organizations__latest_revenue_saas_change %}
Percent (%) change in realized SaaS revenue during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited.
{% enddocs %}

{% docs export_gainsight_organizations__max_churn_month %}
Month that most recent churn event was recorded. This does not include the current incomplete month.
{% enddocs %}

{% docs export_gainsight_organizations__max_discount_ic_end_at %}
The latest discount end date per organization if the organization has an IC pricing discount applied to one of its contracts
{% enddocs %}

{% docs export_gainsight_organizations__max_payment_date %}
Date of the most recently paid invoice
{% enddocs %}

{% docs export_gainsight_organizations__max_saas_revenue_date %}
Most recent timestamp of SaaS revenue recorded in the revenue tables
* Notes:
  * This only includes values where revenue is attributed to a contract ID
  * This only includes revenue streams where is_saas = true
{% enddocs %}

{% docs export_gainsight_organizations__min_integration_date %}
The minimum activated_at for any integration per organisation. Activated_at uses the updated_at when an integration status is "ready".

Note, historical data started collection on Nov 21st 2022.
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_eor_outstanding_at %}
Earliest due_date across current overdue invoices for EOR contacts
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_outstanding_at %}
Earliest due_date across current overdue invoices
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_pending_at %}
Earliest status change to pending of current pending invoices
{% enddocs %}

{% docs export_gainsight_organizations__min_invoice_processing_at %}
Earliest paid_at value for currently processing invoices
{% enddocs %}

{% docs export_gainsight_organizations__min_payment_date %}
Date of the first paid invoice
{% enddocs %}

{% docs export_gainsight_organizations__mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month
{% enddocs %}

{% docs export_gainsight_organizations__mrr_contractor %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for fixed, milestone, and payg contracts.
{% enddocs %}

{% docs export_gainsight_organizations__mrr_eor %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for EOR contracts.
{% enddocs %}

{% docs export_gainsight_organizations__mrr_other %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for non-fixed, milestone, payg, shield and EOR contracts. 
{% enddocs %}

{% docs export_gainsight_organizations__mrr_shield %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for shielded contracts or shield revenue stream.
{% enddocs %}

{% docs export_gainsight_organizations__onboarding_check_list_completed_at %}
Date the organization has completed all onboarding steps on the platform
{% enddocs %}

{% docs export_gainsight_organizations__org_age_in_months %}
The age of the organization in months based on current_date and first_payment_date_including_deposits
{% enddocs %}

{% docs export_gainsight_organizations__organization_id %}
Organization ID in Deel platform
{% enddocs %}

{% docs export_gainsight_organizations__organization_name %}
Organization name in Deel platform
{% enddocs %}

{% docs export_gainsight_organizations__sf_account_id %}
Salesforce account ID (coming from accounts object)
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_eor_outstanding %}
Total amount in USD for overdue invoices on EOR contracts
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_outstanding %}
Total overdue amount in USD
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_pending %}
Total pending amount in USD
{% enddocs %}

{% docs export_gainsight_organizations__total_amount_usd_invoices_processing %}
Total processing amount in USD
{% enddocs %}

{% docs export_gainsight_organizations__total_arr %}
Annual recurring revenue, a projects of revenue where is_arr is true. We utilize the last completed month and multiply the value by 12.
{% enddocs %}

{% docs export_gainsight_organizations__total_arr_non_saas %}
Annual recurring revenue where the revenue stream has is_saas as false
{% enddocs %}

{% docs export_gainsight_organizations__total_arr_saas %}
Annual recurring revenue where the revenue stream has is_saas as true
{% enddocs %}

{% docs export_gainsight_organizations__total_revenue %}
Total revenue over an organization's existence. Includes all revenues streams
{% enddocs %}

{% docs export_gainsight_organizations__total_revenue_contractor %}
Total revenue for Contractor Fees revenue category, collected through organization's existence
{% enddocs %}

{% docs export_gainsight_organizations__total_revenue_eor %}
Total revenue for EOR revenue category, collected through organization's existence
{% enddocs %}

{% docs export_gainsight_organizations__total_revenue_other %}
Total revenue for revenue category outside of EOR, Shield, and Contractor Fees, collected through organization's existence
{% enddocs %}

{% docs export_gainsight_organizations__total_revenue_saas %}
Total revenue for revenue steams where is_saas is true, collected through organization's existence
{% enddocs %}

{% docs export_gainsight_organizations__total_revenue_shield %}
Total revenue for Shield revenue category, collected through organization's existence
{% enddocs %}

{% docs export_gainsight_organizations__updated_at %}
Timestamp that the organization record was last updated
{% enddocs %}












{% docs gainsight_events__event %}
Event name
{% enddocs %}

{% docs gainsight_events__meta_data %}
Dynamic fields that provide more context to the event
{% enddocs %}

{% docs gainsight_events__organization_id %}
Organization ID from vitally accounts table
{% enddocs %}

{% docs gainsight_events__profile_id %}
Profile ID from vitally users table
{% enddocs %}

{% docs gainsight_events__tech_id %}
Technical identifier for the event object
{% enddocs %}

{% docs gainsight_events__admin_link %}
Link to the event object on the Deel internal platform
{% enddocs %}

{% docs gainsight_events__timestamp %}
Timestamp specific to the event schema
{% enddocs %}

{% docs gainsight_events__unique_key %}
Unique identifier for the vitally event
{% enddocs %}
