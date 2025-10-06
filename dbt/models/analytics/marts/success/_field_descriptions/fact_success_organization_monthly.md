# fact_success_organization_monthly

{% docs fact_success_organization_monthly__csm_id %}
Salesforce user ID of the CSM assigned to the organization on the reporting month.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_id_current %}
Salesforce user ID of the CSM assigned to the organization on the current date.
{% enddocs %}

{% docs fact_success_organization_monthly__account_owner_id %}
Salesforce user ID of the Account Onwer assigned to the organization on the reporting month.
{% enddocs %}

{% docs fact_success_organization_monthly__account_owner_id_current %}
Salesforce user ID of the Account Onwer assigned to the organization on the current date.
{% enddocs %}

{% docs fact_success_organization_monthly__reporting_month %}
Month to which the data pertains (taken on the last available day).
{% enddocs %}

{% docs fact_success_organization_monthly__is_active_start_of_last_month %}
A flag that determines whether or not the organization was active at the beginning of the previous reporting month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_active_start_of_2m_ago %}
A flag that determines whether or not the organization was active at the beginning of the month, 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_active_start_of_3m_ago %}
A flag that determines whether or not the organization was active at the beginning of the month, 3 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_active_start_of_12m_ago %}
A flag that determines whether or not the organization was active at the beginning of the month, 12 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_churning_end_of_last_month %}
A flag for organizations which are churning in the previous Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_churning_end_of_2m_ago %}
A flag for organizations which are churning in the 2 months prior the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_churning_end_of_3m_ago %}
A flag for organizations which are churning in the 3 months prior the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_at_risk %}
Flag that indicates whether or not the organization is considered 'at risk' (1 month without SaaS revenue).
{% enddocs %}

{% docs fact_success_organization_monthly__is_churn %}
Flag that indicates whether or not the organization has churned (2 months without SaaS revenue).
{% enddocs %}

{% docs fact_success_organization_monthly__is_flat %}
Flag that indicates whether or not the organization is considered 'flat' (stable SaaS revenue this month, indicating no growth or decline in revenue).
{% enddocs %}

{% docs fact_success_organization_monthly__is_price_down %}
Flag that indicates whether or not the organization decreased SaaS revenue this month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_price_up %}
Flag that indicates whether or not the organization increased SaaS revenue this month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_new_business %}
Flag that indicates whether or not the organization is flagged as 'new' (having SaaS revenue for the first time).
{% enddocs %}

{% docs fact_success_organization_monthly__is_return %}
Flag that indicates whether or not the organization is flagged as 'returning' (returned to active SaaS this month after previously being 'at risk').
{% enddocs %}

{% docs fact_success_organization_monthly__is_win_back %}
Flag that indicates whether or not the organization is flagged as 'won back' (won back this month after having previously churned).
{% enddocs %}

{% docs fact_success_organization_monthly__has_high_risk_competitor_2m %}
Flag to determine whether or not the organization uses any high risk competitor across their tech stack, 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_protected_client_2m %}
Flag to determine whether or not the organization is protected (no / low risk of churning), based on the Risk score (existence of high / medium risk competitors in the tech stack) and Engagement score, 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_missing_churn_main_reason %}
Flag that indicates whether or not the organization is missing the CSM's churn main reason. Only returns TRUE if the organization Is Churned End of Month and Churn Main Reason is null.
{% enddocs %}

{% docs fact_success_organization_monthly__is_missing_churn_sub_reason %}
Flag that indicates whether or not the organization is missing the CSM's churn sub-reason. Only returns TRUE if the organization Is Churned End of Month and Churn Sub Reason is null.
{% enddocs %}

{% docs fact_success_organization_monthly__is_golden_organization_12m %}
Defines if organization had Golden status, 12 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__had_escalations_previous_month %}
Defines if the organization had escalations in the previous month.
{% enddocs %}

{% docs fact_success_organization_monthly__had_escalations_3m_ago %}
Defines if the organization had escalations 3 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_surprise_churn %}
Defines if the organization has a surprise churn (organization had at least 1 escalation created 3 months prior to the Reporting Month and churned within the last 4 months - including the Reporting Month).
{% enddocs %}

{% docs fact_success_organization_monthly__has_order_form %}
Defines if organization had an active Order Form in admin in the reporting month.
{% enddocs %}

{% docs fact_success_organization_monthly__is_payspace_organization %}
Defines if organization only has revenue for the LP product (PaySpace).
{% enddocs %}

{% docs fact_success_organization_monthly__was_payspace_organization_2m %}
Defines if organization only had revenue for the LP product (PaySpace), 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__was_payspace_organization_12m %}
Defines if organization only had revenue for the LP product (PaySpace), 12 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__client_engagement_status_2m %}
The engagement status of the organization 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_engagement_framework_status_2m %}
Classifies the Client's engagement level into a the CSM Engagement Framework categories to be used as an evaluation of CSM's portfolio concentration, 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__engagement_strength_2m %}
Classification of the level of engagement strength for each Organization between 'Disengaged', 'Low Engagement', 'High Engagement' and 'Slack Engagement', 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_client_segment %}
Organization CSM segment at the reporting date.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_client_segment_current %}
Organization CSM segment at the current date.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_client_segment_12m %}
Organization CSM segment 12 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_journey %}
Organization CSM journey at the reporting date.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_journey_current %}
Organization CSM journey at the current date.
{% enddocs %}

{% docs fact_success_organization_monthly__churn_main_reason_current %}
Latest Churn Main Reason attributed by the CSM to the organization.
{% enddocs %}

{% docs fact_success_organization_monthly__churn_sub_reason_current %}
Latest Churn Sub-Reason attributed by the CSM to the organization.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_name %}
Name of the CSM assigned to the organization at the reporting date.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_name_current %}
Name of the CSM assigned to the organization at the current date.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_manager_name %}
Name of the manager of the CSM assigned to the organization at the reporting date.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_manager_name_current %}
Name of the manager of the CSM assigned to the organization at the current date.
{% enddocs %}

{% docs fact_success_organization_monthly__account_owner_name %}
Name of the Account Owner assigned to the organization at the reporting date.
{% enddocs %}

{% docs fact_success_organization_monthly__account_owner_name_current %}
Name of the Account Owner assigned to the organization at the current date.
{% enddocs %}

{% docs fact_success_organization_monthly__sales_role_account_owner %}
Sales role of the Account Owner assigned to the organization at the reporting date.
{% enddocs %}

{% docs fact_success_organization_monthly__sales_role_account_owner_current %}
Sales role of the Account Owner assigned to the organization at the current date.
{% enddocs %}

{% docs fact_success_organization_monthly__saas_generating_primary_product_codes %}
List of all the primary product codes that are generating revenue for the organization in the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__saas_generating_primary_product_codes_2m %}
List of all the primary product codes that are generating revenue for the organization, 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__saas_generating_primary_product_codes_12m %}
List of all the primary product codes that are generating revenue for the organization, 12 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__revenue_usd_1m %}
Organization's revenue (USD) in the previous month.
{% enddocs %}

{% docs fact_success_organization_monthly__saas_revenue_usd_1m %}
Organization's SaaS revenue (USD) in the previous month.
{% enddocs %}

{% docs fact_success_organization_monthly__csm_engagement_framework_score_2m %}
Classifies the Client's engagement level 2 months prior to the Reporting Month into the CSM Engagement Framework scores to be used as an evaluation of CSM's portfolio concentration.
{% enddocs %}

{% docs fact_success_organization_monthly__data_score_2m %}
Score for tech stack data availability and accuracy (1 point for each of the 5 tech stack fields, if correctly filled in), 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__risk_score_2m %}
Score for (lack of) churn risk (1 point for each of the 4 tech stack fields (ATS field is not included in the Risk Score), if they are not one of the main competitors), 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__consolidation_score_2m %}
Score for the CSM's tech stack consolidation efforts. 1 point is attributed if there are no high risk competitors (consolidation is not critical) or if there are 1 or more products with a high risk competitor, with an existing opportunity to consolidate (even if the opportunity has already been closed). Otherwise, 0 points are attributed. Reflecting the information for 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__tech_stack_score_2m %}
Final tech stack score, consisting of the sum of the data_score and risk_score, 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__avg_csat_score %}
Rolling average (12 months) CSAT score (1 - 5) for the organization, based on all survey answers submitted up to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__avg_csat_score_2m %}
Rolling average (12 months) CSAT score (1 - 5) for the organization, based on all survey answers submitted up to 2 months prior to the Reporting Month
{% enddocs %}

{% docs fact_success_organization_monthly__num_saas_generating_primary_products %}
Number of SaaS revenue generating primary products increased when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months.
{% enddocs %}

{% docs fact_success_organization_monthly__overdue_invoices_count %}
Count of overdue invoices (due date in the Reporting Month).
{% enddocs %}

{% docs fact_success_organization_monthly__overdue_invoices_amount %}
Amount in USD of overdue invoices (due date in the Reporting Month).
{% enddocs %}

{% docs fact_success_organization_monthly__total_escalations_1m %}
Total count of escalations created in the previous Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__total_escalations_2m %}
Total count of escalations created 2 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__total_escalations_3m %}
Total count of escalations created 3 months prior to the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__count_csqls_generated %}
Volume of Customer Success Qualified Leads (CSQLs) generated for the organization in the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__count_emails_sent %}
Volume of emails sent to the organization in the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__count_emails_opened %}
Volume of emails opened by the organization in the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__count_emails_clicked %}
Volume of emails clicked by the organization in the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__count_norah_tickets %}
Volume of Zendesk tickets deflected by the AI (Norah) in the Reporting Month.
{% enddocs %}

{% docs fact_success_organization_monthly__count_ai_conversations %}
Volume of conversations with Deel AI in the Reporting Month.
{% enddocs %}
