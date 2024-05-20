
# int_organization_contracts_daily

{% docs int_organization_contracts_daily__contracts_active %}
Total number of contracts active for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__eor_contracts_active %}
Number of EOR contracts active for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__milestone_contracts_active %}
Number of Milestone contracts active for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__fixed_contracts_active %}
Number of Fixed IC contracts active for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__payg_contracts_active %}
Number of Payg contracts active for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__shielded_contracts_active %}
Number of Shielded contracts active for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__hris_contracts_active %}
Number of HRIS contracts active for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__gp_contracts_active %}
Number of GP contracts active for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__peo_contracts_active %}
Number of PEO contracts active for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__terminations_executed %}
Number of contract terminations (completed) for an organization. This included both IC and EOR terminations.
{% enddocs %}

{% docs int_organization_contracts_daily__terminations_addressable_executed %}
Number of terminations completed, and having a value of TRUE for is_addressable
{% enddocs %}

{% docs int_organization_contracts_daily__eor_contracts_gp_migrated %}
Number of EOR contracts migrated to GP for an organization, we utilize the migration date to capture this activity
{% enddocs %}

{% docs int_organization_contracts_daily__benefits_active %}
Number of contracts with an active Benefits Add-on for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__shield_active %}
Number of contracts with an active Shield Add-on for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__hofy_active %}
Number of contracts with an active Hofy Add-on for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__wework_active %}
Number of contracts with an active WeWork Add-on for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__nda_active %}
Number of contracts with an active NDA Add-on for an organization
{% enddocs %}

{% docs int_organization_contracts_daily__background_check_active %}
Number of contracts with an active Background Checks Add-on for an organization
{% enddocs %}




# int_organization_payments_daily

{% docs int_organization_payments_daily__deel_cards_active %}
{% enddocs %}

{% docs int_organization_payments_daily__deel_advances_used %}
{% enddocs %}




# int_organization_zd_tickets_daily

{% docs int_organization_zd_tickets_daily__tickets_created %}
Number of Zendesk tickets created for an organization
{% enddocs %}



# int_organization_csat_daily

{% docs int_organization_csat_daily__reviews_submitted %}
Total number of CSAT reviews recorded for an organization
{% enddocs %}

{% docs int_organization_csat_daily__good_reviews_submitted %}
Number of Good CSAT reviews recorded for an organization
{% enddocs %}

{% docs int_organization_csat_daily__bad_reviews_submitted %}
Number of Bad CSAT reviews recorded for an organization
{% enddocs %}

{% docs int_organization_csat_daily__neutral_reviews_submitted %}
Number of Nuetral CSAT reviews recorded for an organization
{% enddocs %}



# int_organization_invoices_paid_daily

{% docs int_organization_invoices_paid_daily__invoices_paid %}
Total number of invoices paid for an organization
{% enddocs %}

{% docs int_organization_invoices_paid_daily__amount_usd_paid %}
Total invoice amount paid for an organization (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__contractor_invoices_paid %}
Number of Contractor invoices paid for an organization
{% enddocs %}

{% docs int_organization_invoices_paid_daily__contractor_amount_usd_paid %}
Amount paid on Contractor invoices for an organization (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__contractor_fx_invoices_paid %}
Number of Contractor FX invoices paid for an organization
{% enddocs %}

{% docs int_organization_invoices_paid_daily__contractor_fx_amount_usd_paid %}
Amount paid on Contractor FX invoices for an organization (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__deel_invoices_paid %}
Number of Deel invoices paid for an organization
{% enddocs %}

{% docs int_organization_invoices_paid_daily__deel_amount_usd_paid %}
Amount paid on Deel invoices for an organization (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__deel_fx_invoices_paid %}
Number of Deel FX paid for an organization
{% enddocs %}

{% docs int_organization_invoices_paid_daily__deel_fx_amount_usd_paid %}
Amount paid on Deel FX invoices for an organization (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__mass_pay_invoices_paid %}
Number of Mass Pay invoices paid for an organization
{% enddocs %}

{% docs int_organization_invoices_paid_daily__mass_pay_amount_usd_paid %}
Amount paid on Mass Pay invoices for an organization (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__mass_pay_fx_invoices_paid %}
Number of Mass Pay FX invoices paid for an organization
{% enddocs %}

{% docs int_organization_invoices_paid_daily__mass_pay_fx_amount_usd_paid %}
Amount paid on Mass Pay FX invoices for an organization (in usd)
{% enddocs %}






# int_organization_gmv_daily

{% docs int_organization_gmv_daily__gmv_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid, processing, pending, and open
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_paid_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid only
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_processing_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are processing only
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_pending_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are pending only
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_open_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are open only
{% enddocs %}




# int_organization_revenue_daily

{% docs int_organization_revenue_daily__revenue_usd %}
Total revenue recognized for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__mrr_usd %}
Total MRR recognized for an organization, revenue where is_mrr = true
{% enddocs %}

{% docs int_organization_revenue_daily__arr_usd %}
Total ARR recognized for an organization, revenue where is_arr = true and multiplied by 12
{% enddocs %}

{% docs int_organization_revenue_daily__eor_revenue_usd %}
Revenue recognized under revenue category 'EOR' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__contractor_revenue_usd %}
Revenue recognized under revenue category 'Contractor fees' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__shield_revenue_usd %}
Revenue recognized under revenue category 'Deel shield' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__equipment_revenue_usd %}
Revenue recognized under revenue category 'Equipment' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__dpa_revenue_usd %}
Revenue recognized under revenue category 'DPA Agreement' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__premium_revenue_usd %}
Revenue recognized under revenue category 'Premium' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__other_revenue_usd %}
Revenue recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield', 'Equipment', 'DPA Agreement', 'Premium'), for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__eor_mrr_usd %}
MRR recognized under revenue category 'EOR' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__contractor_mrr_usd %}
MRR recognized under revenue category 'Contractor fees' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__shield_mrr_usd %}
MRR recognized under revenue category 'Deel shield' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__other_mrr_usd %}
MRR recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield'), for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__eor_arr_usd %}
ARR recognized under revenue category 'EOR' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__contractor_arr_usd %}
ARR recognized under revenue category 'Contractor fees' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__shield_arr_usd %}
ARR recognized under revenue category 'Deel shield' for an organization
{% enddocs %}

{% docs int_organization_revenue_daily__other_arr_usd %}
ARR recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield'), for an organization
{% enddocs %}




# int_organization_revenue_daily

{% docs int_organization_revenue_monthly__contracts_revenue_contributing %}
Number of contracts that generated revenue above $0 in a given month
{% enddocs %}

{% docs int_organization_revenue_monthly__mrr_usd_prev_1m %}
Total MRR recognized for an organization 1 month prior to the given month
{% enddocs %}

{% docs int_organization_revenue_monthly__mrr_usd_prev_12m %}
Total MRR recognized for an organization 12 months prior to the given month
{% enddocs %}

{% docs int_organization_revenue_monthly__mrr_usd_qual_1m %}
Total MRR recognized for an organization that had revenue recognized 1 month prior to the given month
{% enddocs %}

{% docs int_organization_revenue_monthly__mrr_usd_qual_12m %}
Total MRR recognized for an organization that had revenue recognized 12 months prior to the given month
{% enddocs %}





# int_organization_engage_daily

{% docs int_organization_engage_daily__engage_plugins_active %}
Number of Deel Engage Plugins active
{% enddocs %}

# int_organization_equities_daily

{% docs int_organization_equities_daily__equities_created %}
Number of Equity records created in the specified period
{% enddocs %}

# int_organization_api_daily

{% docs int_organization_api_daily__api_calls_requested %}
Number of API calls made by an organization
{% enddocs %}

# int_contract_addon_daily

{% docs int_contract_addon_daily__date %}
Date spine. Any day until now.
{% enddocs %}

{% docs int_contract_addon_daily__is_month_last_day_or_now %}
Whether the date is the last day of the given month or the current date
{% enddocs %}

{% docs int_contract_addon_daily__business_unit %}
Business unit (always benefit)
{% enddocs %}

# int_organization_deelhr_daily

{% docs int_organization_deelhr_daily__organization_id %}
"the id of the organization - key for joins to other tables"
{% enddocs %}

{% docs int_organization_deelhr_daily__business_unit %}
"The business unit to which the organization belongs."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_custom_data_reports %}
"The number of custom data reports accessed by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_custom_fields %}
"The number of times custom fields were utilized by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_dashboards %}
"The count of dashboard accesses by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_direct_employees %}
"The total number of direct employees associated with the organization."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_direct_employees_logged_in %}
"Number of direct employees who logged in on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_direct_employees_offboarded %}
"Counts the number of employees offboarded on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_direct_employees_onboarded %}
"Number of times direct employees were onboarded on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_mass_edits %}
"Tracks the number of mass edit operations performed by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_org_chart %}
"Number of times the organization chart feature was accessed on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_time_offs %}
"Count of time-off requests or management actions by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_workflows %}
"Indicates the number of times workflow-related features were used by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__date %}
"Any day from 2018 until the current date."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_deel_hr_auto_enabled %}
"Indicates whether the auto-enable feature for Deel HR is activated for the organization."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_deel_hr_enabled %}
"Has Deel Engage feature enabled?"
{% enddocs %}

{% docs int_organization_deelhr_daily__unique_key %}
"Serves as the primary key for the table, uniquely identifying each record."
{% enddocs %}

{% docs int_organization_deelhr_daily__aha_activation_date %}
"The date when AHA (Automated HR Activities) were first activated for the organization."
{% enddocs %}

{% docs int_organization_deelhr_daily__are_direct_employees_logged_in_on_date %}
"Boolean flag indicating if any direct employee logged in on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__are_direct_employees_offboarded_on_date %}
"Boolean flag showing whether any direct employees were offboarded on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__are_direct_employees_onboarded_on_date %}
"Boolean flag indicating if any direct employees were onboarded on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__habit_activation_date %}
"The date when habit-based features were activated for the organization."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_custom_data_reports_used_on_date %}
"Boolean flag indicating whether custom data reports were accessed on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_custom_fields_used_on_date %}
"Shows whether custom fields were used by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_dashboards_used_on_date %}
"Indicates if dashboards were accessed by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_deel_hr_feature_active_on_date %}
"Boolean flag denoting if any Deel HR feature was active for the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_hr_aha_active_on_date %}
"Boolean indicator if HR AHA (Automated HR Activities) were active on the date."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_hr_habit_active_on_date %}
"Boolean flag that indicates if the habit is active on the date - once a habit or setup date is established, it will be forever true."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_hr_setup_active_on_date %}
"Boolean flag that indicates if the setup is active
{% enddocs %}

{% docs int_organization_deelhr_daily__is_mass_edits_used_on_date %}
"Reflects whether mass edits were performed by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_org_chart_used_on_date %}
"Indicates if the org chart feature was utilized by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_time_offs_used_on_date %}
"Shows if any time-off related features were used by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__is_workflow_used_on_date %}
"Boolean flag indicating if workflow features were used by the organization on the specified date."
{% enddocs %}

{% docs int_organization_deelhr_daily__setup_activation_date %}
"The date when setup for Deel HR features was completed for the organization."
{% enddocs %}

{% docs int_organization_deelhr_daily__count_number_of_workers_mass_edited %}
"The date when setup for Deel HR features was completed for the organization."
{% enddocs %}


# int_profile_addon_daily

{% docs int_worker_addon_daily__date %}
Date spine. Any day until now.
{% enddocs %}

{% docs int_worker_addon_daily__is_month_last_day_or_now %}
Whether the date is the last day of the given month or the current date
{% enddocs %}

