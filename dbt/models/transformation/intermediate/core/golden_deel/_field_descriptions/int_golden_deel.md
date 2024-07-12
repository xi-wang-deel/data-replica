{% docs int_golden_deel__golden_deel_history_id %}
ID indicating a record for a specific organization at a specific timestamp.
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
Usage level of background check feature - number of active contracts with performed background check in last 6 months; no_adoption = 0; adopted >0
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

{% docs int_golden_deel__referral_made_usage_level %}
Usage level of referrals made - number of valid referrals made by client profile; adopted = at least 1 referral made in the last 6 months
{% enddocs %}

{% docs int_golden_deel__referral_closed_usage_level %}
Usage level of referrals closed - number of successfully closed referrals made by client profile; adopted = at least 1 successfully closed referral in the last 6 months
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

{% docs int_golden_deel__referral_made_definition %}
Definition of referral made threshold. Useful for reading historical data and checking if it changed over time.
{% enddocs %}

{% docs int_golden_deel__referral_closed_definition %}
Definition of referral closed threshold. Useful for reading historical data and checking if it changed over time.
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

{% docs int_golden_deel__count_entities %}
Number of organization's entities
{% enddocs %}

{% docs int_golden_deel__count_made_referrals %}
Number of valid referrals made by clients
{% enddocs %}

{% docs int_golden_deel__count_closed_referrals %}
Number of valid closed referrals made by clients (deal was successful)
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

{% docs int_golden_deel__active_contracts_with_background_check %}
Number of active contracts that have background check done in the last 6 months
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

{% docs int_golden_deel__points_engagement_referral_made %}
Points granted for CSMs for referrals made.
{% enddocs %}

{% docs int_golden_deel__points_engagement_referral_closed %}
Points granted for CSMs for referrals closed.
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

{% docs int_golden_deel__points_integration_time_tracking %}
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
