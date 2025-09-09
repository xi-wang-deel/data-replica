# int_golden_deel

{% docs int_golden_deel__golden_deel_history_id %}
ID indicating a record for a specific organization at a specific timestamp.
{% enddocs %}

{% docs int_golden_deel__observed_at %}
Timestamp indicating when the GD records have been saved to the history table.
{% enddocs %}

{% docs int_golden_deel__account_csm_segment %}
CSM segment from salesforce
{% enddocs %}

{% docs int_golden_deel__company_segment %}
Company segment from salesforce
{% enddocs %}

{% docs int_golden_deel__company_size_segment %}
Company size segment from salesforce
{% enddocs %}

{% docs int_golden_deel__industry %}
Company industry from salesforce
{% enddocs %}

{% docs int_golden_deel__legal_company_name_clean %}
Clean legal name of an organization
{% enddocs %}

{% docs int_golden_deel__organization_admin_emails %}
List of admin emails from an organization
{% enddocs %}

{% docs int_golden_deel__csm %}
CSM name
{% enddocs %}

{% docs int_golden_deel__workflows_usage_level %}
Usage level of workflows feature - number of active workflows per org; no_adoption =0; early_adoption <2; adopted  >=2
{% enddocs %}

{% docs int_golden_deel__org_structure_usage_level %}
Usage level of org structure feature.
{% enddocs %}

{% docs int_golden_deel__org_chart_usage_level %}
Usage level of org chart feature - % active workers with direct manager assigned; definition comes from deel_hr_activation; no_adoption <85%; adopted >=85%
{% enddocs %}

{% docs int_golden_deel__deel_hr_usage_level %}
Usage level of deel HR feature - % active workers added to deel HR; definition comes from deel_hr_activation; no_adoption <100%; adopted =100%
{% enddocs %}

{% docs int_golden_deel__roles_usage_level %}
Usage level of roles feature - adopted = 2+ non_admin roles assigned
{% enddocs %}

{% docs int_golden_deel__equipment_usage_level %}
Usage level of equipment feature - % of active contracts with at least one equipment; no_adoption = 0%; early_adoption <10%; adopted >=10%
{% enddocs %}

{% docs int_golden_deel__autopay_usage_level %}
Usage level of autopay feature - % of active IC and EOR contracts with at least one invoice paid with automation; no_adoption = 0%; early_adoption <30%; adopted >=30%
{% enddocs %}

{% docs int_golden_deel__documents_usage_level %}
Usage level of documents feature - % of active contracts with document engagement (submission, signature, acknowledgement) in last 180 days;; no_adoption = 0%; early_adoption <2%; adopted >=2%
{% enddocs %}

{% docs int_golden_deel__travel_insurance_usage_level %}
Usage level of travel insurance feature - % of active contracts with travel insurance; no_adoption = 0%; early_adoption <5%; adopted >=5%
{% enddocs %}

{% docs int_golden_deel__background_check_usage_level %}
Usage level of background check feature - number of contracts with BGC out of the last 3 contracts created per organization; no_adoption = 0; adopted >0
{% enddocs %}

{% docs int_golden_deel__expenses_usage_level %}
Usage level of expenses feature - % of active contracts with expense in last 3 months; no_adoption 0%; early_adoption <30%; adopted >=30%
{% enddocs %}

{% docs int_golden_deel__equity_usage_level %}
Usage level of equity feature - % of active contracts with equity tracked (granted or offered); no_adoption 0%; early_adoption <5%; adopted >=5%
{% enddocs %}

{% docs int_golden_deel__time_off_usage_level %}
Usage level of time off feature - % of active contracts (all except IC) with time off requests submitted; no_adoption 0%; early_adoption <20%; adopted >=20%
{% enddocs %}

{% docs int_golden_deel__custom_field_usage_level %}
Usage level of custom fields feature - % of active workers with at least one custom field value applied; no_adoption =0%; early_adoption <10%; adopted >=10%
{% enddocs %}

{% docs int_golden_deel__benefits_usage_level %}
Usage level of benefits feature - % of active contracts (EOR) with active benefits enrollment; no_adoption 0 contracts; early_adoption less than 3 contracts enrolled when active EOR contracts >= 5; adopted (at least 1 or 3) contracts enrolled when active EOR contracts (< 5 or >=5)
{% enddocs %}

{% docs int_golden_deel__misclassification_assessment_usage_level %}
Usage level of misclassification assessment feature - % of active contracts (IC) with misclassification assessment in the last 12 months; no_adoption 0%; early_adoption <10%; adopted >=10%
{% enddocs %}

{% docs int_golden_deel__deel_ai_usage_level %}
Usage level of Deel AI feature - number of unique conversations with Deel AI; adopted = at least 5 conversations in the last 30 days or 15 conversations in the last 90 days; early_adoption = at least one conversation in the last 90 days; no_adoption = 0 conversations
{% enddocs %}

{% docs int_golden_deel__stakeholder_seniority_level_finance_usage_level %}
Finance sponsor seniority level in Gainsights; adopted = score 4 or 5 (VP+); no_adoption = score below 4 or missing
{% enddocs %}

{% docs int_golden_deel__stakeholder_seniority_level_hr_usage_level %}
HR sponsor seniority level in Gainsights; adopted = score 4 or 5 (VP+); no_adoption = score below 4 or missing
{% enddocs %}

{% docs int_golden_deel__peo_autopayroll_usage_level %}
Feature enabled on organization level; no_adoption: not anabled; adopted: enabled'
{% enddocs %}

{% docs int_golden_deel__workflows_threshold_definition %}
Definition of workflows threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__org_structure_threshold_definition %}
Definition of org_structure threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__org_chart_threshold_definition %}
Definition of org_chart threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__deel_hr_threshold_definition %}
Definition of deel_hr threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__roles_threshold_definition %}
Definition of roles threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__equipment_threshold_definition %}
Definition of equipment threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__autopay_threshold_definition %}
Definition of autopay threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__documents_threshold_definition %}
Definition of documents threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__travel_insurance_threshold_definition %}
Definition of travel_insurance threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__background_check_threshold_definition %}
Definition of background_check threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__expenses_threshold_definition %}
Definition of expenses threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__equity_threshold_definition %}
Definition of equity threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__time_off_threshold_definition %}
Definition of time_off threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__custom_field_threshold_definition %}
Definition of custom_field threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__benefits_threshold_definition %}
Definition of benefits threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__misclassification_assessment_threshold_definition %}
Definition of misclassification_assessment threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__deel_ai_threshold_definition %}
Definition of Deel AI threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__stakeholder_seniority_level_finance_definition %}
Definition of finance stakeholder seniority level threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__stakeholder_seniority_level_hr_definition %}
Definition of HR stakeholder seniority level threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__peo_autopayroll_threshold_definition %}
Definition of PEO autopayroll threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__active_ic_contracts %}
Number of active IC contracts
{% enddocs %}

{% docs int_golden_deel__active_gp_contracts %}
Number of active GP contracts
{% enddocs %}

{% docs int_golden_deel__active_hris_contracts %}
Number of active HRIS contracts
{% enddocs %}

{% docs int_golden_deel__active_eor_contracts %}
Number of active EOR contracts
{% enddocs %}

{% docs int_golden_deel__active_peo_contracts %}
Number of active PEO contracts
{% enddocs %}

{% docs int_golden_deel__active_ic_milestone_contracts %}
Number of active IC milestone contracts
{% enddocs %}

{% docs int_golden_deel__active_ic_fixed_contracts %}
Number of active IC fixed contracts
{% enddocs %}

{% docs int_golden_deel__active_ic_payg_contracts %}
Number of active IC payg contracts
{% enddocs %}

{% docs int_golden_deel__active_ic_shielded_contracts %}
Number of active IC shielded contracts
{% enddocs %}

{% docs int_golden_deel__total_active_contracts %}
Number of active contracts of all types
{% enddocs %}

{% docs int_golden_deel__active_eor_contracts_with_mobility %}
Number of active EOR contracts with mobility
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_premium %}
Number of active IC premium contracts
{% enddocs %}

{% docs int_golden_deel__active_hourly_eor_contracts %}
Number of active EOR contracts with hourly reporting
{% enddocs %}

{% docs int_golden_deel__pct_active_hourly_eor_contracts %}
Prcentage of active EOR contracts with hourly reporting
{% enddocs %}

{% docs int_golden_deel__count_entities %}
Number of organization's entities
{% enddocs %}

{% docs int_golden_deel__count_active_ats_integrations %}
Number of active ATS integrations
{% enddocs %}

{% docs int_golden_deel__count_active_bookkeeping_integrations %}
Number of active bookkeeping integrations
{% enddocs %}

{% docs int_golden_deel__count_active_calendar_integrations %}
Number of active calendar integrations
{% enddocs %}

{% docs int_golden_deel__count_active_company_communications_integrations %}
Number of active company communications integrations
{% enddocs %}

{% docs int_golden_deel__count_active_expense_management_integrations %}
Number of active expense management integrations
{% enddocs %}

{% docs int_golden_deel__count_active_hris_integrations %}
Number of active HRIS integrations
{% enddocs %}

{% docs int_golden_deel__count_active_sso_integrations %}
Number of active SSO integrations
{% enddocs %}

{% docs int_golden_deel__count_active_equity_integrations %}
Number of active equity integrations
{% enddocs %}

{% docs int_golden_deel__count_active_time_tracking_integrations %}
Number of active time tracking integrations
{% enddocs %}

{% docs int_golden_deel__total_active_workflows_per_org %}
Number of active workflows per organization
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_equipment %}
Number of active contracts that have at least one equipment assigned
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_autopay %}
Number of active contracts that have at least one autopay invoice
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_documents %}
Number of active contracts that engaged with document feature (signature, acknowledgement, submission)
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_travel_insurance %}
Number of active contracts with travel insurance
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_expenses %}
Number of active contracts that have expenses in last 3 months
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_equity %}
Number of active contracts that have equity tracked
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_time_off %}
Number of active contracts that have time off request submitted
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_benefits %}
Number of active contracts enrolled to any benefit
{% enddocs %}

{% docs int_golden_deel__active_contracts_with_misclassification_assessment %}
Number of active contracts with misclassification assessment in the last 12 months
{% enddocs %}

{% docs int_golden_deel__deel_ai_conversations_last_30_days %}
Number of Deel AI conversations in the last 30 days
{% enddocs %}

{% docs int_golden_deel__deel_ai_conversations_last_90_days %}
Number of Deel AI conversations in the last 90 days
{% enddocs %}

{% docs int_golden_deel__profiles_with_org_admin_role %}
Number of profiles with org_admin role assigned
{% enddocs %}

{% docs int_golden_deel__profiles_with_team_admin_role %}
Number of non org_admin profiles with team_admin role assigned
{% enddocs %}

{% docs int_golden_deel__profiles_with_non_admin_role %}
Number of non org_admin and team_admin profiles with any other role assigned
{% enddocs %}

{% docs int_golden_deel__active_workers_using_custom_fields_with_value %}
Number of active workers using custom field with value
{% enddocs %}

{% docs int_golden_deel__pct_active_contracts_with_equipment %}
Ratio of active IC contracts that has at least one equipment assigned out of all IC contracts
{% enddocs %}

{% docs int_golden_deel__pct_active_contracts_with_autopay %}
Ratio of active IC contracts that have at least one autopay invoice out of all active IC contracts
{% enddocs %}

{% docs int_golden_deel__pct_active_contracts_with_documents %}
Ratio of active contracts that engaged with document feature (signature, acknowledgement, submission) out of all active contracts
{% enddocs %}

{% docs int_golden_deel__pct_active_contracts_with_travel_insurance %}
Ratio of active EOR and IC shielded contracts that have travel insurance out of all active EOR and IC shielded contracts
{% enddocs %}

{% docs int_golden_deel__pct_active_contracts_with_expenses %}
Ratio of active EOR contracts that have expenses recorded in the last 3 months out of all active EOR contracts
{% enddocs %}

{% docs int_golden_deel__pct_active_contracts_with_equity %}
Ratio of active contracts that have equity granter or offered out of all active contracts.
{% enddocs %}

{% docs int_golden_deel__pct_active_contracts_with_time_off %}
Ratio of active contracts that have time off requests submitted out of all active contracts except IC.
{% enddocs %}

{% docs int_golden_deel__pct_active_workers_with_custom_field_value %}
Ratio of active workers with at least one custom field value applied out of all active workers.
{% enddocs %}

{% docs int_golden_deel__pct_active_contracts_with_benefits %}
Ratio of active EOR employees enrolled to at least one benefit out of all active EOR workers.
{% enddocs %}

{% docs int_golden_deel__pct_active_contracts_with_misclassification_assessment %}
Ratio of active IC workers with misclassification assessment of all active IC workers.
{% enddocs %}

{% docs int_golden_deel__feature_points %}
Part of CSM scoring system - 1 feature adopted = 1 point; sum of points from all tracked features
{% enddocs %}

{% docs int_golden_deel__points_feature_workflows %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_deel_hr_org_structure %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_org_chart %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_deel_hr %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_roles %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_equipment %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_autopay %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_documents %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_travel_insurance %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_background_check %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_expenses %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_equity %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_time_off %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_custom_field %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_benefits %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_misclassification_assessment %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_deel_ai %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_feature_peo_autopayroll %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__points_engagement_stakeholder_seniority_finance %}
Points granted for CSMs for finance client's stakeholder seniority level.
{% enddocs %}

{% docs int_golden_deel__points_engagement_stakeholder_seniority_hr %}
Points granted for CSMs for HR client's stakeholder seniority level.
{% enddocs %}

{% docs int_golden_deel__points_product_gp %}
Points granted for CSMs due to product adoption.
{% enddocs %}

{% docs int_golden_deel__points_product_eor %}
Points granted for CSMs due to product adoption.
{% enddocs %}

{% docs int_golden_deel__points_product_peo %}
Points granted for CSMs due to product adoption.
{% enddocs %}

{% docs int_golden_deel__points_product_ic %}
Points granted for CSMs due to product adoption.
{% enddocs %}

{% docs int_golden_deel__points_product_ic_shielded %}
Points granted for CSMs due to product adoption.
{% enddocs %}

{% docs int_golden_deel__points_product_eor_with_mobility %}
Points granted for CSMs due to product adoption.
{% enddocs %}

{% docs int_golden_deel__points_product_hourly_eor %}
Points granted for CSMs due to product adoption.
{% enddocs %}

{% docs int_golden_deel__points_product_org_entities %}
Points granted for CSMs due to product adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_ats %}
Points granted for CSMs due to integration adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_bookkeeping %}
Points granted for CSMs due to integration adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_calendar %}
Points granted for CSMs due to integration adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_company_communications %}
Points granted for CSMs due to integration adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_expense_management %}
Points granted for CSMs due to integration adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_hris %}
Points granted for CSMs due to integration adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_deel_engage %}
Points granted for CSMs due to integration adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_sso %}
Points granted for CSMs due to integration adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_equity %}
Points granted for CSMs due to integration adoption.
{% enddocs %}

{% docs int_golden_deel__points_integration_api %}
Points granted for CSM due to API integration adoption.
{% enddocs %}

{% docs int_golden_deel__product_points %}
Part of CSM scoring system - 1 product active = 1 point; sum of points from all tracked products
{% enddocs %}

{% docs int_golden_deel__integration_points %}
Part of CSM scoring system - 1 active integration = 1 point; sum of points from all tracked integrations
{% enddocs %}

{% docs int_golden_deel__engagement_points %}
Part of CSM scoring system - 1 engagement item = 1 point; sum of points from all engagement items
{% enddocs %}

{% docs int_golden_deel__total_points %}
Part of CSM scoring system - sum of feature, product and integration points
{% enddocs %}

{% docs int_golden_deel__golden_threshold %}
Number of points required to reach golden status.
{% enddocs %}

{% docs int_golden_deel__has_feature_org_structure_adopted %}
Flag (T/F) indicating if org structure is adopted by organization.
{% enddocs %}

{% docs int_golden_deel__is_org_chart_adopted %}
Flag (T/F) indicating if org chart is adopted by organization. Adopted in this case mean >85% of workers with a direct manager assigned.
{% enddocs %}

{% docs int_golden_deel__is_deel_hr_adopted %}
Flag (T/F) indicating if Deel HR is adopted by organization. Adopted in this case mean all their workforce added to Deel.
{% enddocs %}

{% docs int_golden_deel__is_peo_autopayroll_adopted %}
Flag (T/F) indicating if PEO autopayroll is adopted by organization.
{% enddocs %}

{% docs int_golden_deel__has_deel_iq_enabled %}
Has Deel IQ feature enabled?
{% enddocs %}

{% docs int_golden_deel__is_golden_organization %}
Flag (T/F) indicating if an organization is "Golden organization". Golden organization has at least 10 points collected from features, products and integratios
{% enddocs %}

{% docs int_golden_deel__is_deel_engage_enabled %}
Has Deel Engage feature enabled?
{% enddocs %}

{% docs int_golden_deel__is_api_integration_adopted %}
Has API integration adopted?
{% enddocs %}

{% docs int_golden_deel__count_hris_profiles_eor_equity_enabled %}
Count HRIS profiles that have EOR equity service enabled.
{% enddocs %}

{% docs int_golden_deel__pct_active_hris_profiles_eor_equity_enabled %}
% of active HRIS profiles with EOR equity service enabled.
{% enddocs %}

{% docs int_golden_deel__eor_equity_service_threshold_definition %}
Definition of EOR equity service threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__eor_equity_service_usage_level %}
Usage level of EOR equity service - adopted = Equity servcie is enabled for 5% or more hris profiles, early_adoption =  less than 5% of contracts with equity, no_adoption = 0%
{% enddocs %}

{% docs int_golden_deel__has_eor_equity_service_adopted %}
Flag (T/F) indicating if EOR equity service is adopted by organization.
{% enddocs %}

{% docs int_golden_deel__points_eor_equity_service %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__is_org_an_eor_cost_calculator_user %}
Flag (T/F) indicating if the organization uses the EOR cost calculator.
{% enddocs %}

{% docs int_golden_deel__eor_cost_calculator_threshold_definition %}
Definition of EOR cost calculator usage threshold. Useful for tracking changes over time.
{% enddocs %}

{% docs int_golden_deel__eor_cost_calculator_usage_level %}
Usage level of EOR cost calculator - high = actively used, moderate = occasionally used, low = rarely used, none = not used.
{% enddocs %}

{% docs int_golden_deel__has_eor_cost_calculator_adopted %}
Flag (T/F) indicating if the EOR cost calculator has been adopted by the organization.
{% enddocs %}

{% docs int_golden_deel__points_eor_cost_calculator %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__pct_ic_profiles_w_ongoing_approved_advance %}
% of IC profiles with ongoing approved advance requests.
{% enddocs %}

{% docs int_golden_deel__deel_advance_threshold_definition %}
Definition of Deel advance usage threshold. Helps in analyzing trends and policy changes over time.
{% enddocs %}

{% docs int_golden_deel__deel_advance_usage_level %}
Usage level of Deel advance - high = frequently used, moderate = occasionally used, low = rarely used, none = not used.
{% enddocs %}

{% docs int_golden_deel__has_deel_advance_adopted %}
Flag (T/F) indicating if the organization has adopted Deel advance.
{% enddocs %}

{% docs int_golden_deel__points_deel_advance %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__count_custom_reports_30d %}
Count of custom reports generated by the organization in the past 30 days.
{% enddocs %}

{% docs int_golden_deel__deel_hr_custom_reports_threshold_definition %}
Definition of Deel HR custom reports usage threshold. Useful for tracking report generation trends.
{% enddocs %}

{% docs int_golden_deel__deel_hr_custom_reports_usage_level %}
Usage level of Deel HR custom reports - high = frequent use, moderate = occasional use, low = rare use, none = not used.
{% enddocs %}

{% docs int_golden_deel__has_deel_hr_custom_reports_adopted %}
Flag (T/F) indicating if the organization has adopted Deel HR custom reports.
{% enddocs %}

{% docs int_golden_deel__points_deel_hr_custom_reports %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__pct_orgs_w_autobilling %}
% of organizations using automated billing.
{% enddocs %}

{% docs int_golden_deel__client_payment_automated_billing_threshold_definition %}
Definition of automated billing threshold. Useful for assessing adoption trends.
{% enddocs %}

{% docs int_golden_deel__client_payment_automated_billing_usage_level %}
Usage level of automated billing - high = fully automated, moderate = partially automated, low = minimal automation, none = manual only.
{% enddocs %}

{% docs int_golden_deel__has_client_payment_automated_billing_adopted %}
Flag (T/F) indicating if the organization has adopted automated billing.
{% enddocs %}

{% docs int_golden_deel__points_client_payment_automated_billing %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__pct_orgs_w_prefunded_balance %}
% of organizations maintaining a prefunded balance.
{% enddocs %}

{% docs int_golden_deel__client_payment_prefunding_threshold_definition %}
Definition of client payment prefunding threshold. Useful for monitoring prefunding trends.
{% enddocs %}

{% docs int_golden_deel__client_payment_prefunding_usage_level %}
Usage level of client payment prefunding - high = consistently prefunded, moderate = occasionally prefunded, low = rarely prefunded, none = no prefunding.
{% enddocs %}

{% docs int_golden_deel__has_client_payment_prefunding_adopted %}
Flag (T/F) indicating if the organization has adopted client payment prefunding.
{% enddocs %}

{% docs int_golden_deel__points_client_payment_prefunding %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__pct_active_gp_contracts_w_expenses %}
% of active GP contracts with expenses.
{% enddocs %}

{% docs int_golden_deel__gp_expenses_threshold_definition %}
Definition of GP expenses threshold. Useful for tracking historical trends.
{% enddocs %}

{% docs int_golden_deel__gp_expenses_usage_level %}
Usage level of GP expenses - high = significant expenses, moderate = moderate expenses, low = minimal expenses, none = no expenses.
{% enddocs %}

{% docs int_golden_deel__has_gp_expenses_adopted %}
Flag (T/F) indicating if the organization has adopted GP expenses.
{% enddocs %}

{% docs int_golden_deel__points_gp_expenses %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__deel_it_threshold_definition %}
Definition of Deel IT threshold. Useful for tracking historical trends.
{% enddocs %}

{% docs int_golden_deel__deel_it_usage_level %}
Usage level of Deel IT (enabled / not enabled).
{% enddocs %}

{% docs int_golden_deel__has_deel_it_adopted %}
Flag (T/F) indicating if the organization has enabled Deel IT.
{% enddocs %}

{% docs int_golden_deel__points_product_deel_it %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__is_deel_it_enabled %}
Flag (1/0) indicating if the organization has enabled Deel IT.
{% enddocs %}

{% docs int_golden_deel__deel_advocate_threshold_definition %}
Definition of Deel IT threshold. Useful for tracking historical trends.
{% enddocs %}

{% docs int_golden_deel__deel_advocate_usage_level %}
Usage level of Deel Advocate (adopted / not adopted)
{% enddocs %}

{% docs int_golden_deel__has_deel_advocate_adopted %}
Flag (1/0) indicating if the organization is deel advocate.
{% enddocs %}

{% docs int_golden_deel__points_deel_advocate %}
Points granted for CSMs due to feature adoption.
{% enddocs %}

{% docs int_golden_deel__is_org_deel_advocate %}
Flag (T/F) indicating if the organization is deel advocate.
{% enddocs %}

{% docs int_golden_deel__points_eor_bundle %}
Points granted for CSMs for adopting a following EOR product bundle: EOR contracts + EOR Expenses + EOR Benefits + Deel AI + Deel HR Org Chart + Deel HR Time Off
{% enddocs %}

{% docs int_golden_deel__points_ic_bundle %}
Points granted for CSMs for adopting a following IC product bundle: IC contracts + Deel AI + Deel HR Org Chart + Deel HR Time Off + Deel HR
{% enddocs %}

{% docs int_golden_deel__points__deelhr_bundle %}
Points granted for CSMs for adopting a following Deel HR product bundle: Deel HR + Deel HR Time Off + Deel HR Org Structure + Deel HR Custom Fields
{% enddocs %}

{% docs int_golden_deel__bundle_points %}
Total points granted for CSMs due to bundle adoption.
{% enddocs %}

{% docs int_golden_deel__sso_integrations_threshold_definition %}
Definition of SSO integrations threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__integrations_hris_threshold_definition %}
Definition of HRIS integrations threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__integrations_expense_management_threshold_definition %}
Definition of expense management integrations threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__company_communications_integrations_threshold_definition %}
Definition of company communications integrations threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__has_integration_calendar_adopted %}
Flag (T/F) indicating if the organization has adopted a calendar integration.
{% enddocs %}

{% docs int_golden_deel__eor_contracts_threshold_definition %}
Definition of EOR contracts threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__integrations_accounting_usage_level %}
Usage level of accounting integrations.
{% enddocs %}

{% docs int_golden_deel__hris_contracts_usage_level %}
Usage level of HRIS contracts.
{% enddocs %}

{% docs int_golden_deel__has_eor_contracts_adopted %}
Flag (T/F) indicating if the organization has adopted EOR contracts.
{% enddocs %}

{% docs int_golden_deel__has_feature_misclassification_assessment_adopted %}
Flag (T/F) indicating if the organization has adopted the misclassification assessment feature.
{% enddocs %}

{% docs int_golden_deel__count_profiles_w_non_admin_roles_assigned %}
Count of profiles with non-admin roles assigned within the organization.
{% enddocs %}

{% docs int_golden_deel__has_ic_contracts_adopted %}
Flag (T/F) indicating if the organization has adopted IC contracts.
{% enddocs %}

{% docs int_golden_deel__has_integration_accounting_adopted %}
Flag (T/F) indicating if the organization has adopted an accounting integration.
{% enddocs %}

{% docs int_golden_deel__has_feature_equity_adopted %}
Flag (T/F) indicating if the organization has adopted the equity feature.
{% enddocs %}

{% docs int_golden_deel__has_eor_mobility_contracts_adopted %}
Flag (T/F) indicating if the organization has adopted EOR mobility contracts.
{% enddocs %}

{% docs int_golden_deel__eor_contracts_usage_level %}
Usage level of EOR contracts within the organization.
{% enddocs %}

{% docs int_golden_deel__integrations_hris_usage_level %}
Usage level of HRIS integrations within the organization.
{% enddocs %}

{% docs int_golden_deel__integrations_ats_threshold_definition %}
Definition of ATS integrations threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__has_engagement_seniority_level_finance_adopted %}
Flag (T/F) indicating if the organization has adopted engagement seniority level for finance.
{% enddocs %}

{% docs int_golden_deel__stakeholder_seniority_level_hr %}
Seniority level of HR stakeholders within the organization.
{% enddocs %}

{% docs int_golden_deel__pct_active_expense_management_integrations %}
Percentage of active expense management integrations within the organization.
{% enddocs %}

{% docs int_golden_deel__pct_active_ats_integrations %}
Percentage of active ATS integrations within the organization.
{% enddocs %}

{% docs int_golden_deel__integrations_equity_threshold_definition %}
Definition of equity integrations threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__ic_contracts_threshold_definition %}
Definition of IC contracts threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__integrations_equity_usage_level %}
Usage level of equity integrations within the organization.
{% enddocs %}

{% docs int_golden_deel__ic_shielded_contracts_threshold_definition %}
Definition of IC shielded contracts threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__integrations_ats_usage_level %}
Usage level of ATS integrations within the organization.
{% enddocs %}

{% docs int_golden_deel__has_feature_roles_adopted %}
Flag (T/F) indicating if the organization has adopted the roles feature.
{% enddocs %}

{% docs int_golden_deel__has_integration_hris_adopted %}
Flag (T/F) indicating if the organization has adopted an HRIS integration.
{% enddocs %}

{% docs int_golden_deel__has_feature_documents_adopted %}
Flag (T/F) indicating if the organization has adopted the documents feature.
{% enddocs %}

{% docs int_golden_deel__peo_contracts_usage_level %}
Usage level of PEO contracts within the organization.
{% enddocs %}

{% docs int_golden_deel__count_contracts_w_bgc_last_3_contracts %}
Count of contracts with background checks in the last 3 contracts.
{% enddocs %}

{% docs int_golden_deel__has_integration_ats_adopted %}
Flag (T/F) indicating if the organization has adopted an ATS integration.
{% enddocs %}

{% docs int_golden_deel__has_feature_autopay_adopted %}
Flag (T/F) indicating if the organization has adopted the autopay feature.
{% enddocs %}

{% docs int_golden_deel__gp_contracts_usage_level %}
Flag (T/F) indicating if the organization has GP contracts usage level.
{% enddocs %}

{% docs int_golden_deel__has_background_check_adopted %}
Flag (T/F) indicating if the organization has adopted background check.
{% enddocs %}

{% docs int_golden_deel__stakeholder_seniority_level_finance %}
Level of seniority of the stakeholder in the finance department.
{% enddocs %}

{% docs int_golden_deel__hris_contracts_threshold_definition %}
Definition of HRIS contracts threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__has_feature_custom_field_adopted %}
Flag (T/F) indicating if the organization has adopted custom fields in the feature.
{% enddocs %}

{% docs int_golden_deel__pct_active_company_communications_integrations %}
Percentage of active company communications integrations in the organization.
{% enddocs %}

{% docs int_golden_deel__has_integration_expense_management_adopted %}
Flag (T/F) indicating if the organization has adopted expense management integrations.
{% enddocs %}

{% docs int_golden_deel__has_hris_contracts_adopted %}
Flag (T/F) indicating if the organization has adopted HRIS contracts.
{% enddocs %}

{% docs int_golden_deel__has_feature_expenses_adopted %}
Flag (T/F) indicating if the organization has adopted the feature for expenses.
{% enddocs %}

{% docs int_golden_deel__sso_integrations_usage_level %}
Usage level of SSO integrations within the organization.
{% enddocs %}

{% docs int_golden_deel__integrations_accounting_threshold_definition %}
Definition of the accounting integrations threshold.
{% enddocs %}

{% docs int_golden_deel__count_clients_payment_autopay %}
Count of clients using payment autopay.
{% enddocs %}

{% docs int_golden_deel__integrations_expense_management_usage_level %}
Usage level of integrations for expense management.
{% enddocs %}

{% docs int_golden_deel__ic_contracts_usage_level %}
Usage level of IC contracts within the organization.
{% enddocs %}

{% docs int_golden_deel__has_feature_benefits_adopted %}
Flag (T/F) indicating if the organization has adopted benefits feature.
{% enddocs %}

{% docs int_golden_deel__eor_mobility_contracts_threshold_definition %}
Definition of EOR mobility contracts threshold.
{% enddocs %}

{% docs int_golden_deel__has_feature_workflows_adopted %}
Flag (T/F) indicating if the organization has adopted workflows feature.
{% enddocs %}

{% docs int_golden_deel__pct_active_hris_integrations %}
Percentage of active HRIS integrations in the organization.
{% enddocs %}

{% docs int_golden_deel__pct_active_equity_integrations %}
Percentage of active equity integrations in the organization.
{% enddocs %}

{% docs int_golden_deel__peo_contracts_threshold_definition %}
Definition of PEO contracts threshold.
{% enddocs %}

{% docs int_golden_deel__has_feature_time_off_adopted %}
Flag (T/F) indicating if the organization has adopted time off feature.
{% enddocs %}

{% docs int_golden_deel__ic_shielded_contracts_usage_level %}
Usage level of IC shielded contracts.
{% enddocs %}

{% docs int_golden_deel__has_ic_shielded_contracts_adopted %}
Flag (T/F) indicating if the organization has adopted IC shielded contracts.
{% enddocs %}

{% docs int_golden_deel__has_engagement_seniority_level_hr_adopted %}
Flag (T/F) indicating if the organization has adopted seniority level engagement in HR.
{% enddocs %}

{% docs int_golden_deel__integrations_calendar_threshold_definition %}
Definition of calendar integrations threshold.
{% enddocs %}

{% docs int_golden_deel__gp_contracts_threshold_definition %}
Definition of GP contracts threshold.
{% enddocs %}

{% docs int_golden_deel__has_feature_travel_insurance_adopted %}
Flag (T/F) indicating if the organization has adopted travel insurance feature.
{% enddocs %}

{% docs int_golden_deel__has_hourly_eor_contracts_adopted %}
Flag (T/F) indicating if the organization has adopted hourly EOR contracts.
{% enddocs %}

{% docs int_golden_deel__has_sso_integrationso_adopted %}
Flag (T/F) indicating if the organization has adopted SSO integrations.
{% enddocs %}

{% docs int_golden_deel__has_feature_deel_ai_adopted %}
Flag (T/F) indicating if the organization has adopted Deel AI feature.
{% enddocs %}

{% docs int_golden_deel__has_peo_contracts_adopted %}
Flag (T/F) indicating if the organization has adopted PEO contracts.
{% enddocs %}

{% docs int_golden_deel__pct_active_sso_integrations %}
Percentage of active SSO integrations in the organization.
{% enddocs %}

{% docs int_golden_deel__has_gp_contracts_adopted %}
Flag (T/F) indicating if the organization has adopted GP contracts.
{% enddocs %}

{% docs int_golden_deel__pct_active_bookkeeping_integrations %}
Percentage of active bookkeeping integrations in the organization.
{% enddocs %}

{% docs int_golden_deel__pct_eor_contracts_with_mobility %}
Percentage of EOR contracts with mobility in the organization.
{% enddocs %}

{% docs int_golden_deel__hourly_eor_contracts_usage_level %}
Usage level of hourly EOR contracts.
{% enddocs %}

{% docs int_golden_deel__has_feature_peo_autopayroll_adopted %}
Flag (T/F) indicating if the organization has adopted PEO autopayroll feature.
{% enddocs %}

{% docs int_golden_deel__has_active_contracts %}
Flag (T/F) indicating if the organization has active contracts.
{% enddocs %}

{% docs int_golden_deel__pct_active_calendar_integrations %}
Percentage of active calendar integrations in the organization.
{% enddocs %}

{% docs int_golden_deel__pct_profiles_w_non_admin_roles_assigned %}
Percentage of profiles with non-admin roles assigned in the organization.
{% enddocs %}

{% docs int_golden_deel__company_communications_integrations_usage_level %}
Usage level of company communications integrations.
{% enddocs %}

{% docs int_golden_deel__integrations_calendar_usage_level %}
Usage level of calendar integrations in the organization.
{% enddocs %}

{% docs int_golden_deel__eor_mobility_contracts_usage_level %}
Usage level of EOR mobility contracts in the organization.
{% enddocs %}

{% docs int_golden_deel__hourly_eor_contracts_threshold_definition %}
Definition of hourly EOR contracts threshold.
{% enddocs %}

{% docs int_golden_deel__has_integration_equity_adopted %}
Flag (T/F) indicating if the organization has adopted equity integration.
{% enddocs %}

{% docs int_golden_deel__has_integration_company_communications_adopted %}
Flag (T/F) indicating if the organization has adopted company communications integration.
{% enddocs %}

{% docs int_golden_deel__has_feature_equipment_adopted %}
Flag (T/F) indicating if the organization has adopted equipment feature.
{% enddocs %}

{% docs int_golden_deel__pct_workers_w_org_structure_or_relation_assigned %}
% Workers with org structure or relation assigned.
{% enddocs %}


# deprecated dimensions

{% docs int_golden_deel__active_contracts_with_background_check %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__count_closed_referrals %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__count_made_referrals %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__pct_active_eor_contracts %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__pct_active_gp_contracts %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__pct_active_hris_contracts %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__pct_active_ic_contracts %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__pct_active_ic_shielded_contracts %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__pct_active_peo_contracts %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__points_engagement_referral_closed %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__points_engagement_referral_made %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__points_integration_time_tracking %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__referral_closed_definition %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__referral_closed_usage_level %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__referral_made_definition %}
Deprecated column
{% enddocs %}

{% docs int_golden_deel__referral_made_usage_level %}
Deprecated column
{% enddocs %}