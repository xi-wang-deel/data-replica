view: golden_deel {
  sql_table_name:
    -- if dev -- dev_analytics.core.golden_deel
    -- if prod -- analytics.core.golden_deel
    ;;


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:04/10/25;;
## Updated date:04/10/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    primary_key: yes
    label: "Organization ID"
    group_label: "Organization details"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: legal_company_name_clean {
    label: "Legal Company Name Clean"
    group_label: "Organization details"
    type: string
    sql: ${TABLE}.legal_company_name_clean ;;
    description: "Clean legal name of an organization"
  }

  dimension: organization_admin_emails {
    label: "Organization Admin Emails"
    group_label: "Organization details"
    type: string
    sql: ${TABLE}.organization_admin_emails ;;
    description: "List of admin emails from an organization"
  }

  dimension: company_size_segment {
    label: "Company Size Segment"
    group_label: "Organization details"
    type: string
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment from salesforce"
  }

  dimension: company_segment {
    label: "Company Segment"
    group_label: "Organization details"
    type: string
    sql: ${TABLE}.company_segment ;;
    description: "Company segment from salesforce"
  }

  dimension: account_csm_segment {
    label: "Account Csm Segment"
    group_label: "Organization details"
    type: string
    sql: ${TABLE}.account_csm_segment ;;
    description: "CSM segment from salesforce"
  }

  dimension: industry {
    label: "Industry"
    group_label: "Organization details"
    type: string
    sql: ${TABLE}.industry ;;
    description: "Company industry from salesforce"
  }

  dimension: csm {
    label: "Csm"
    group_label: "Organization details"
    type: string
    sql: ${TABLE}.csm ;;
    description: "CSM name"
  }

  dimension: csm_journey {
    label: "Csm Journey"
    group_label: "Organization details"
    type: string
    sql: ${TABLE}.csm_journey ;;
    description: "Gainsight calculates CSM journey as CSM Owned if: CSM Client Segment is not SMB - Pooled Scale, status is active and stage is not onboarding.
OR if: Status is active and First Payment Date > Last 30 days (aka 30+ days ago).
If neither of these groups of arguments are true, the company's CSM journey is set to Escalations Only."
  }

  dimension: count_entities {
    label: "Number of entities"
    group_label: "Organization details"
    type: number
    sql: ${TABLE}.count_entities ;;
    description: "Number of organization's entities"
  }

  dimension: is_deel_engage_enabled {
    label: "Is Deel Engage enabled"
    group_label: "Integrations"
    type: yesno
    sql: ${TABLE}.is_deel_engage_enabled ;;
    description: "Has Deel Engage feature enabled?"
  }

  dimension: is_organization_churned {
    label: "Is Organization Churned"
    group_label: "Organization details"
    type: yesno
    sql: ${TABLE}.is_organization_churned ;;
    description: "True/False – An organization is considered churned if its last payment was made more than two months ago, meaning no SaaS revenue has been generated during that period.
If this value is null, it indicates that the organization has not yet started generating SaaS revenue, resulting in an undefined churn status."
  }

  dimension: total_active_contracts {
    label: "Total active contracts"
    group_label: "Active contracts"
    type: number
    sql: ${TABLE}.total_active_contracts ;;
    description: "Number of active contracts of all types"
  }

  dimension: has_active_contracts {
    type: yesno
    group_label: "Active contracts"
    sql: ${TABLE}.has_active_contracts ;;
    description: "Flag T/F indicating whether Org currently has active contracts of any type."
  }

  dimension: is_api_integration_adopted {
    label: "Is API integration adopted"
    group_label: "Integrations: API"
    type: yesno
    sql: ${TABLE}.is_api_integration_adopted ;;
    description: "Has API integration adopted?"
  }

  dimension: active_profiles_with_documents {
    type: number
    group_label: "Feature: Documents"
    sql: ${TABLE}.active_profiles_with_documents ;;
    description: "Count profiles with documents"
  }

  dimension: pct_active_profiles_with_documents {
    type: number
    group_label: "Feature: Documents"
    sql: ${TABLE}.pct_active_profiles_with_documents ;;
    description: "% of profiles with documents out of all eligible"
  }

  dimension: documents_threshold_definition {
    label: "Documents Threshold Definition"
    group_label: "Feature: Documents"
    type: string
    sql: ${TABLE}.documents_threshold_definition ;;
    description: "Definition of documents threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: documents_usage_level {
    label: "Documents Usage Level"
    group_label: "Feature: Documents"
    type: string
    sql: ${TABLE}.documents_usage_level ;;
    description: "Usage level of documents feature - % of active contracts with document engagement (submission, signature, acknowledgement) in last 180 days;; no_adoption = 0%; early_adoption <2%; adopted >=2%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_documents_adopted {
    type: yesno
    group_label: "Engagement: Stakeholder Seniority Level"
    sql: ${TABLE}.has_feature_documents_adopted ;;
    description: "Flag T/F indicating adoption of documents feature."
  }

  dimension: stakeholder_seniority_level_finance {
    type: number
    group_label: "Engagement: Stakeholder Seniority Level"
    sql: ${TABLE}.stakeholder_seniority_level_finance ;;
    description: "Level of client seniority"
  }

  dimension: stakeholder_seniority_level_finance_definition {
    label: "Stakeholder Seniority Level Finance Definition"
    group_label: "Engagement: Stakeholder Seniority Level"
    type: string
    sql: ${TABLE}.stakeholder_seniority_level_finance_definition ;;
    description: "Definition of finance stakeholder seniority level threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: stakeholder_seniority_level_finance_usage_level {
    label: "Stakeholder Seniority Level Finance Usage Level"
    group_label: "Engagement: Stakeholder Seniority Level"
    type: string
    sql: ${TABLE}.stakeholder_seniority_level_finance_usage_level ;;
    description: "Finance sponsor seniority level in Gainsights; adopted = score 4 or 5 (VP+); no_adoption = score below 4 or missing"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_engagement_seniority_level_finance_adopted {
    type: yesno
    group_label: "Engagement: Stakeholder Seniority Level"
    sql: ${TABLE}.has_engagement_seniority_level_finance_adopted ;;
    description: "Is seniority level adopted (finance)"
  }

  dimension: stakeholder_seniority_level_hr {
    type: number
    group_label: "Engagement: Stakeholder Seniority Level"
    sql: ${TABLE}.stakeholder_seniority_level_hr ;;
    description: "Level of client seniority"
  }

  dimension: stakeholder_seniority_level_hr_definition {
    label: "Stakeholder Seniority Level Hr Definition"
    group_label: "Engagement: Stakeholder Seniority Level"
    type: string
    sql: ${TABLE}.stakeholder_seniority_level_hr_definition ;;
    description: "Definition of HR stakeholder seniority level threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: stakeholder_seniority_level_hr_usage_level {
    label: "Stakeholder Seniority Level Hr Usage Level"
    group_label: "Engagement: Stakeholder Seniority Level"
    type: string
    sql: ${TABLE}.stakeholder_seniority_level_hr_usage_level ;;
    description: "HR sponsor seniority level in Gainsights; adopted = score 4 or 5 (VP+); no_adoption = score below 4 or missing"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_engagement_seniority_level_hr_adopted {
    type: yesno
    group_label: "Feature: Background Check"
    sql: ${TABLE}.has_engagement_seniority_level_hr_adopted ;;
    description: "Is seniority level adopted (HR)"
  }

  dimension: count_contracts_w_bgc_last_3_contracts {
    type: number
    group_label: "Feature: Background Check"
    sql: ${TABLE}.count_contracts_w_bgc_last_3_contracts ;;
    description: "Count how many contracts (out of last 3 created) has background check."
  }

  dimension: background_check_threshold_definition {
    label: "Background Check Threshold Definition"
    group_label: "Feature: Background Check"
    type: string
    sql: ${TABLE}.background_check_threshold_definition ;;
    description: "Definition of background_check threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: background_check_usage_level {
    label: "Background Check Usage Level"
    group_label: "Feature: Background Check"
    type: string
    sql: ${TABLE}.background_check_usage_level ;;
    description: "Usage level of background check feature - number of contracts with BGC out of the last 3 contracts created per organization; no_adoption = 0; adopted >0"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_background_check_adopted {
    type: yesno
    group_label: "Feature: Background Check"
    sql: ${TABLE}.has_background_check_adopted ;;
    description: "Is background check adopted?"
  }

  dimension: active_contracts_with_travel_insurance {
    label: "Active Contracts with Travel Insurance"
    group_label: "Feature: Travel Insurance"
    type: number
    sql: ${TABLE}.active_contracts_with_travel_insurance ;;
    description: "Number of active contracts with travel insurance"
  }

  dimension: pct_active_contracts_with_travel_insurance {
    label: "% Active contracts with travel insurance"
    group_label: "Feature: Travel Insurance"
    type: number
    sql: ${TABLE}.pct_active_contracts_with_travel_insurance ;;
    description: "Ratio of active EOR and IC shielded contracts that have travel insurance out of all active EOR and IC shielded contracts"
  }

  dimension: travel_insurance_threshold_definition {
    label: "Travel Insurance Threshold Definition"
    group_label: "Feature: Travel Insurance"
    type: string
    sql: ${TABLE}.travel_insurance_threshold_definition ;;
    description: "Definition of travel_insurance threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: travel_insurance_usage_level {
    label: "Travel Insurance Usage Level"
    group_label: "Feature: Travel Insurance"
    type: string
    sql: ${TABLE}.travel_insurance_usage_level ;;
    description: "Usage level of travel insurance feature - % of active contracts with travel insurance; no_adoption = 0%; early_adoption <5%; adopted >=5%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_travel_insurance_adopted {
    type: yesno
    group_label: "Feature: Travel Insurance"
    sql: ${TABLE}.has_feature_travel_insurance_adopted ;;
    description: "Is travel insurance feature adopted?"
  }

  dimension: active_contracts_with_expenses {
    label: "Active Contracts with Expenses"
    group_label: "Feature: EOR Expenses"
    type: number
    sql: ${TABLE}.active_contracts_with_expenses ;;
    description: "Number of active contracts that have expenses in last 3 months"
  }

  dimension: pct_active_contracts_with_expenses {
    label: "% Active contracts with expenses"
    group_label: "Feature: EOR Expenses"
    type: number
    sql: ${TABLE}.pct_active_contracts_with_expenses ;;
    description: "Ratio of active EOR contracts that have expenses recorded in the last 3 months out of all active EOR contracts"
  }

  dimension: expenses_threshold_definition {
    label: "Expenses Threshold Definition"
    group_label: "Feature: EOR Expenses"
    type: string
    sql: ${TABLE}.expenses_threshold_definition ;;
    description: "Definition of expenses threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: expenses_usage_level {
    label: "Expenses Usage Level"
    group_label: "Feature: EOR Expenses"
    type: string
    sql: ${TABLE}.expenses_usage_level ;;
    description: "Usage level of expenses feature - % of active contracts with expense in last 3 months; no_adoption 0%; early_adoption <30%; adopted >=30%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_expenses_adopted {
    type: yesno
    group_label: "Feature: EOR Expenses"
    sql: ${TABLE}.has_feature_expenses_adopted ;;
    description: "Is expenses feature adopted?"
  }

  dimension: active_contracts_with_equity {
    label: "Active Contracts with Equity"
    group_label: "Feature: Equity"
    type: number
    sql: ${TABLE}.active_contracts_with_equity ;;
    description: "Number of active contracts that have equity tracked"
  }

  dimension: pct_active_contracts_with_equity {
    label: "% Active contracts with equity"
    group_label: "Feature: Equity"
    type: number
    sql: ${TABLE}.pct_active_contracts_with_equity ;;
    description: "Ratio of active contracts that have equity granter or offered out of all active contracts."
  }

  dimension: equity_threshold_definition {
    label: "Equity Threshold Definition"
    group_label: "Feature: Equity"
    type: string
    sql: ${TABLE}.equity_threshold_definition ;;
    description: "Definition of equity threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: equity_usage_level {
    label: "Equity Usage Level"
    group_label: "Feature: Equity"
    type: string
    sql: ${TABLE}.equity_usage_level ;;
    description: "Usage level of equity feature - % of active contracts with equity tracked (granted or offered); no_adoption 0%; early_adoption <5%; adopted >=5%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_equity_adopted {
    type: yesno
    group_label: "Feature: Equity"
    sql: ${TABLE}.has_feature_equity_adopted ;;
    description: ""
  }

  dimension: active_contracts_with_time_off {
    label: "Active Contracts with Time Off"
    group_label: "Feature: Time Off"
    type: number
    sql: ${TABLE}.active_contracts_with_time_off ;;
    description: "Number of active contracts that have time off request submitted"
  }

  dimension: pct_active_contracts_with_time_off {
    label: "% Active contracts with time off"
    group_label: "Feature: Time Off"
    type: number
    sql: ${TABLE}.pct_active_contracts_with_time_off ;;
    description: "Ratio of active contracts that have time off requests submitted out of all active contracts except IC."
  }

  dimension: time_off_threshold_definition {
    label: "Time Off Threshold Definition"
    group_label: "Feature: Time Off"
    type: string
    sql: ${TABLE}.time_off_threshold_definition ;;
    description: "Definition of time_off threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: time_off_usage_level {
    label: "Time Off Usage Level"
    group_label: "Feature: Time Off"
    type: string
    sql: ${TABLE}.time_off_usage_level ;;
    description: "Usage level of time off feature - % of active contracts (all except IC) with time off requests submitted; no_adoption 0%; early_adoption <20%; adopted >=20%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_time_off_adopted {
    type: yesno
    group_label: "Feature: Time Off"
    sql: ${TABLE}.has_feature_time_off_adopted ;;
    description: ""
  }

  dimension: active_workers_using_custom_fields_with_value {
    label: "Active Workers Using Custom Fields with Value"
    group_label: "Feature: Custom Field"
    type: number
    sql: ${TABLE}.active_workers_using_custom_fields_with_value ;;
    description: "Number of active workers using custom field with value"
  }

  dimension: pct_active_workers_with_custom_field_value {
    label: "% Active workers with custom field value"
    group_label: "Feature: Custom Field"
    type: number
    sql: ${TABLE}.pct_active_workers_with_custom_field_value ;;
    description: "Ratio of active workers with at least one custom field value applied out of all active workers."
  }

  dimension: custom_field_threshold_definition {
    label: "Custom Field Threshold Definition"
    group_label: "Feature: Custom Field"
    type: string
    sql: ${TABLE}.custom_field_threshold_definition ;;
    description: "Definition of custom_field threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: custom_field_usage_level {
    label: "Custom Field Usage Level"
    group_label: "Feature: Custom Field"
    type: string
    sql: ${TABLE}.custom_field_usage_level ;;
    description: "Usage level of custom fields feature - % of active workers with at least one custom field value applied; no_adoption =0%; early_adoption <10%; adopted >=10%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_custom_field_adopted {
    type: yesno
    group_label: "Feature: Custom Field"
    sql: ${TABLE}.has_feature_custom_field_adopted ;;
    description: ""
  }

  dimension: active_contracts_with_benefits {
    label: "Active Contracts with Benefits"
    group_label: "Feature: EOR Benefits"
    type: number
    sql: ${TABLE}.active_contracts_with_benefits ;;
    description: "Number of active contracts enrolled to any benefit"
  }

  dimension: pct_active_contracts_with_benefits {
    label: "% Active contracts with benefits"
    group_label: "Feature: EOR Benefits"
    type: number
    sql: ${TABLE}.pct_active_contracts_with_benefits ;;
    description: "Ratio of active EOR employees enrolled to at least one benefit out of all active EOR workers."
  }

  dimension: benefits_threshold_definition {
    label: "Benefits Threshold Definition"
    group_label: "Feature: EOR Benefits"
    type: string
    sql: ${TABLE}.benefits_threshold_definition ;;
    description: "Definition of benefits threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: benefits_usage_level {
    label: "Benefits Usage Level"
    group_label: "Feature: EOR Benefits"
    type: string
    sql: ${TABLE}.benefits_usage_level ;;
    description: "Usage level of benefits feature - % of active contracts (EOR) with active benefits enrollment; no_adoption 0 contracts; early_adoption less than 3 contracts enrolled when active EOR contracts >= 5; adopted (at least 1 or 3) contracts enrolled when active EOR contracts (< 5 or >=5)"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_benefits_adopted {
    type: yesno
    group_label: "Feature: EOR Benefits"
    sql: ${TABLE}.has_feature_benefits_adopted ;;
    description: ""
  }

  dimension: active_profiles_with_misclassification_assessment {
    type: number
    group_label: "Feature: Misclassification Assessment"
    sql: ${TABLE}.active_profiles_with_misclassification_assessment ;;
    description: ""
  }

  dimension: pct_active_profiles_with_misclassification_assessment {
    type: number
    group_label: "Feature: Misclassification Assessment"
    sql: ${TABLE}.pct_active_profiles_with_misclassification_assessment ;;
    description: ""
  }

  dimension: misclassification_assessment_threshold_definition {
    label: "Misclassification Assessment Threshold Definition"
    group_label: "Feature: Misclassification Assessment"
    type: string
    sql: ${TABLE}.misclassification_assessment_threshold_definition ;;
    description: "Definition of misclassification_assessment threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: misclassification_assessment_usage_level {
    label: "Misclassification Assessment Usage Level"
    group_label: "Feature: Misclassification Assessment"
    type: string
    sql: ${TABLE}.misclassification_assessment_usage_level ;;
    description: "Usage level of misclassification assessment feature - % of active contracts (IC) with misclassification assessment in the last 12 months; no_adoption 0%; early_adoption <10%; adopted >=10%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_misclassification_assessment_adopted {
    type: yesno
    group_label: "Feature: Misclassification Assessment"
    sql: ${TABLE}.has_feature_misclassification_assessment_adopted ;;
    description: ""
  }

  dimension: deel_ai_conversations_last_30_days {
    label: "Deel Ai Conversations Last 30 Days"
    group_label: "Feature: Deel AI"
    type: number
    sql: ${TABLE}.deel_ai_conversations_last_30_days ;;
    description: "Number of Deel AI conversations in the last 30 days"
  }

  dimension: deel_ai_threshold_definition {
    label: "Deel Ai Threshold Definition"
    group_label: "Feature: Deel AI"
    type: string
    sql: ${TABLE}.deel_ai_threshold_definition ;;
    description: "Definition of Deel AI threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: deel_ai_usage_level {
    label: "Deel Ai Usage Level"
    group_label: "Feature: Deel AI"
    type: string
    sql: ${TABLE}.deel_ai_usage_level ;;
    description: "Usage level of Deel AI feature - number of unique conversations with Deel AI; adopted = at least 5 conversations in the last 30 days or 15 conversations in the last 90 days; early_adoption = at least one conversation in the last 90 days; no_adoption = 0 conversations"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_deel_ai_adopted {
    type: yesno
    group_label: "Feature: Deel AI"
    sql: ${TABLE}.has_feature_deel_ai_adopted ;;
    description: ""
  }

  dimension: is_peo_autopayroll_adopted {
    label: "Is PEO Autopayroll adopted"
    group_label: "Feature: PEO Autopayroll"
    type: yesno
    sql: ${TABLE}.is_peo_autopayroll_adopted ;;
    description: "Flag (T/F) indicating if PEO autopayroll is adopted by organization."
  }

  dimension: peo_autopayroll_threshold_definition {
    label: "Peo Autopayroll Threshold Definition"
    group_label: "Feature: PEO Autopayroll"
    type: string
    sql: ${TABLE}.peo_autopayroll_threshold_definition ;;
    description: "Definition of PEO autopayroll threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: peo_autopayroll_usage_level {
    label: "Peo Autopayroll Usage Level"
    group_label: "Feature: PEO Autopayroll"
    type: string
    sql: ${TABLE}.peo_autopayroll_usage_level ;;
    description: "Feature enabled on organization level; no_adoption: not anabled; adopted: enabled"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_peo_autopayroll_adopted {
    type: yesno
    group_label: "Feature: PEO Autopayroll"
    sql: ${TABLE}.has_feature_peo_autopayroll_adopted ;;
    description: ""
  }

  dimension: total_active_workflows_per_org {
    label: "Total active workflows per org"
    group_label: "Feature: Workflows"
    type: number
    sql: ${TABLE}.total_active_workflows_per_org ;;
    description: "Number of active workflows per organization"
  }

  dimension: workflows_threshold_definition {
    label: "Workflows Threshold Definition"
    group_label: "Feature: Workflows"
    type: string
    sql: ${TABLE}.workflows_threshold_definition ;;
    description: "Definition of workflows threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: workflows_usage_level {
    label: "Workflows Usage Level"
    group_label: "Feature: Workflows"
    type: string
    sql: ${TABLE}.workflows_usage_level ;;
    description: "Usage level of workflows feature - number of active workflows per org; no_adoption =0; early_adoption <2; adopted  >=2"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_workflows_adopted {
    type: yesno
    group_label: "Feature: Workflows"
    sql: ${TABLE}.has_feature_workflows_adopted ;;
    description: ""
  }

  dimension: org_structure_threshold_definition {
    label: "Org Structure Threshold Definition"
    group_label: "Feature: Org Structure"
    type: string
    sql: ${TABLE}.org_structure_threshold_definition ;;
    description: "Definition of org_structure threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: org_structure_usage_level {
    label: "Org Structure Usage Level"
    group_label: "Feature: Org Structure"
    type: string
    sql: ${TABLE}.org_structure_usage_level ;;
    description: "Usage level of org structure feature - % workers with org structure or relation assigned; definition comes from deel_hr_org_structure_adoption; no_adoption <80%; adopted >=80%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_org_structure_adopted {
    label: "Is Org Structure adopted"
    group_label: "Feature: Org Structure"
    type: yesno
    sql: ${TABLE}.has_feature_org_structure_adopted ;;
    description: "Flag (T/F) indicating if org structure is adopted by organization."
  }

  dimension: deel_hr_threshold_definition {
    label: "Deel Hr Threshold Definition"
    group_label: "Feature: Deel HR"
    type: string
    sql: ${TABLE}.deel_hr_threshold_definition ;;
    description: "Definition of deel_hr threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: deel_hr_usage_level {
    label: "Deel Hr Usage Level"
    group_label: "Feature: Deel HR"
    type: string
    sql: ${TABLE}.deel_hr_usage_level ;;
    description: "Usage level of deel HR feature - % active workers added to deel HR; definition comes from deel_hr_activation; no_adoption <100%; adopted =100%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: is_deel_hr_adopted {
    label: "Is Deel HR adopted"
    group_label: "Feature: Deel HR"
    type: yesno
    sql: ${TABLE}.is_deel_hr_adopted ;;
    description: "Flag (T/F) indicating if Deel HR is adopted by organization. Adopted in this case mean all their workforce added to Deel."
  }

  dimension: count_clients_payment_autopay {
    type: number
    group_label: "Feature: Autopay"
    sql: ${TABLE}.count_clients_payment_autopay ;;
    description: ""
  }

  dimension: autopay_threshold_definition {
    label: "Autopay Threshold Definition"
    group_label: "Feature: Autopay"
    type: string
    sql: ${TABLE}.autopay_threshold_definition ;;
    description: "Definition of autopay threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: autopay_usage_level {
    label: "Autopay Usage Level"
    group_label: "Feature: Autopay"
    type: string
    sql: ${TABLE}.autopay_usage_level ;;
    description: "Usage level of autopay feature - % of active IC and EOR contracts with at least one invoice paid with automation; no_adoption = 0%; early_adoption <30%; adopted >=30%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_autopay_adopted {
    type: yesno
    group_label: "Feature: Autopay"
    sql: ${TABLE}.has_feature_autopay_adopted ;;
    description: ""
  }

  dimension: active_ic_contracts {
    label: "Active IC contracts"
    group_label: "Product: IC"
    type: number
    sql: ${TABLE}.active_ic_contracts ;;
    description: "Number of active IC contracts"
  }

  dimension: pct_active_ic_contracts {
    type: number
    group_label: "Product: IC"
    sql: ${TABLE}.pct_active_ic_contracts ;;
    description: ""
  }

  dimension: ic_contracts_threshold_definition {
    type: string
    group_label: "Product: IC"
    sql: ${TABLE}.ic_contracts_threshold_definition ;;
    description: ""
  }

  dimension: ic_contracts_usage_level {
    type: string
    group_label: "Product: IC"
    sql: ${TABLE}.ic_contracts_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_ic_contracts_adopted {
    type: yesno
    group_label: "Product: IC"
    sql: ${TABLE}.has_ic_contracts_adopted ;;
    description: ""
  }

  dimension: active_gp_contracts {
    label: "Active GP contracts"
    group_label: "Product: GP"
    type: number
    sql: ${TABLE}.active_gp_contracts ;;
    description: "Number of active GP contracts"
  }

  dimension: pct_active_gp_contracts {
    type: number
    group_label: "Product: GP"
    sql: ${TABLE}.pct_active_gp_contracts ;;
    description: ""
  }

  dimension: gp_contracts_threshold_definition {
    type: string
    group_label: "Product: GP"
    sql: ${TABLE}.gp_contracts_threshold_definition ;;
    description: ""
  }

  dimension: gp_contracts_usage_level {
    type: string
    group_label: "Product: GP"
    sql: ${TABLE}.gp_contracts_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_gp_contracts_adopted {
    type: yesno
    group_label: "Product: GP"
    sql: ${TABLE}.has_gp_contracts_adopted ;;
    description: ""
  }

  dimension: active_hris_contracts {
    label: "Active HRIS contracts"
    hidden: yes
    type: number
    sql: ${TABLE}.active_hris_contracts ;;
    description: "Number of active HRIS contracts"
  }

  dimension: pct_active_hris_contracts {
    type: number
    hidden: yes
    sql: ${TABLE}.pct_active_hris_contracts ;;
    description: ""
  }

  dimension: hris_contracts_threshold_definition {
    type: string
    hidden: yes
    sql: ${TABLE}.hris_contracts_threshold_definition ;;
    description: ""
  }

  dimension: hris_contracts_usage_level {
    type: string
    hidden: yes
    sql: ${TABLE}.hris_contracts_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_hris_contracts_adopted {
    type: yesno
    hidden: yes
    sql: ${TABLE}.has_hris_contracts_adopted ;;
    description: ""
  }

  dimension: active_eor_contracts {
    label: "Active EOR contracts"
    group_label: "Product: EOR"
    type: number
    sql: ${TABLE}.active_eor_contracts ;;
    description: "Number of active EOR contracts"
  }

  dimension: pct_active_eor_contracts {
    type: number
    group_label: "Product: EOR"
    sql: ${TABLE}.pct_active_eor_contracts ;;
    description: ""
  }

  dimension: eor_contracts_threshold_definition {
    type: string
    group_label: "Product: EOR"
    sql: ${TABLE}.eor_contracts_threshold_definition ;;
    description: ""
  }

  dimension: eor_contracts_usage_level {
    type: string
    group_label: "Product: EOR"
    sql: ${TABLE}.eor_contracts_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_eor_contracts_adopted {
    type: yesno
    group_label: "Product: EOR"
    sql: ${TABLE}.has_eor_contracts_adopted ;;
    description: ""
  }

  dimension: active_peo_contracts {
    label: "Active PEO contracts"
    group_label: "Product: PEO"
    type: number
    sql: ${TABLE}.active_peo_contracts ;;
    description: "Number of active PEO contracts"
  }

  dimension: pct_active_peo_contracts {
    type: number
    group_label: "Product: PEO"
    sql: ${TABLE}.pct_active_peo_contracts ;;
    description: ""
  }

  dimension: peo_contracts_threshold_definition {
    type: string
    group_label: "Product: PEO"
    sql: ${TABLE}.peo_contracts_threshold_definition ;;
    description: ""
  }

  dimension: peo_contracts_usage_level {
    type: string
    group_label: "Product: PEO"
    sql: ${TABLE}.peo_contracts_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_peo_contracts_adopted {
    type: yesno
    group_label: "Product: PEO"
    sql: ${TABLE}.has_peo_contracts_adopted ;;
    description: ""
  }

  dimension: active_ic_shielded_contracts {
    label: "Active IC Shielded contracts"
    group_label: "Product: IC Shield"
    type: number
    sql: ${TABLE}.active_ic_shielded_contracts ;;
    description: "Number of active IC shielded contracts"
  }

  dimension: pct_active_ic_shielded_contracts {
    type: number
    group_label: "Product: IC Shield"
    sql: ${TABLE}.pct_active_ic_shielded_contracts ;;
    description: ""
  }

  dimension: ic_shielded_contracts_threshold_definition {
    type: string
    group_label: "Product: IC Shield"
    sql: ${TABLE}.ic_shielded_contracts_threshold_definition ;;
    description: ""
  }

  dimension: ic_shielded_contracts_usage_level {
    type: string
    group_label: "Product: IC Shield"
    sql: ${TABLE}.ic_shielded_contracts_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_ic_shielded_contracts_adopted {
    type: yesno
    group_label: "Product: IC Shield"
    sql: ${TABLE}.has_ic_shielded_contracts_adopted ;;
    description: ""
  }

  dimension: active_eor_contracts_with_mobility {
    label: "Active EOR contracts with mobility"
    group_label: "Product: EOR Mobility"
    type: number
    sql: ${TABLE}.active_eor_contracts_with_mobility ;;
    description: "Number of active EOR contracts with mobility"
  }

  dimension: pct_eor_contracts_with_mobility {
    type: number
    group_label: "Product: EOR Mobility"
    sql: ${TABLE}.pct_eor_contracts_with_mobility ;;
    description: ""
  }

  dimension: eor_mobility_contracts_threshold_definition {
    type: string
    group_label: "Product: EOR Mobility"
    sql: ${TABLE}.eor_mobility_contracts_threshold_definition ;;
    description: ""
  }

  dimension: eor_mobility_contracts_usage_level {
    type: string
    group_label: "Product: EOR Mobility"
    sql: ${TABLE}.eor_mobility_contracts_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_eor_mobility_contracts_adopted {
    type: yesno
    group_label: "Product: EOR Mobility"
    sql: ${TABLE}.has_eor_mobility_contracts_adopted ;;
    description: ""
  }

  dimension: active_hourly_eor_contracts {
    label: "Active EOR hourly contracts"
    group_label: "Product: EOR hourly"
    type: number
    sql: ${TABLE}.active_hourly_eor_contracts ;;
    description: "Number of active EOR contracts with hourly reporting"
  }

  dimension: pct_active_hourly_eor_contracts {
    type: number
    group_label: "Product: EOR hourly"
    sql: ${TABLE}.pct_active_hourly_eor_contracts ;;
    description: ""
  }

  dimension: hourly_eor_contracts_threshold_definition {
    type: string
    group_label: "Product: EOR hourly"
    sql: ${TABLE}.hourly_eor_contracts_threshold_definition ;;
    description: ""
  }

  dimension: hourly_eor_contracts_usage_level {
    type: string
    group_label: "Product: EOR hourly"
    sql: ${TABLE}.hourly_eor_contracts_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_hourly_eor_contracts_adopted {
    type: yesno
    group_label: "Product: EOR hourly"
    sql: ${TABLE}.has_hourly_eor_contracts_adopted ;;
    description: ""
  }

  dimension: count_active_ats_integrations {
    label: "Count active ATS integrations"
    group_label: "Integrations: ATS"
    type: number
    sql: ${TABLE}.count_active_ats_integrations ;;
    description: "Number of active ATS integrations"
  }

  dimension: pct_active_ats_integrations {
    type: number
    group_label: "Integrations: ATS"
    sql: ${TABLE}.pct_active_ats_integrations ;;
    description: ""
  }

  dimension: integrations_ats_threshold_definition {
    type: string
    group_label: "Integrations: ATS"
    sql: ${TABLE}.integrations_ats_threshold_definition ;;
    description: ""
  }

  dimension: integrations_ats_usage_level {
    type: string
    group_label: "Integrations: ATS"
    sql: ${TABLE}.integrations_ats_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_integration_ats_adopted {
    type: yesno
    group_label: "Integrations: ATS"
    sql: ${TABLE}.has_integration_ats_adopted ;;
    description: ""
  }

  dimension: count_active_bookkeeping_integrations {
    label: "Count active Accounting integrations"
    group_label: "Integrations: Accounting"
    type: number
    sql: ${TABLE}.count_active_bookkeeping_integrations ;;
    description: "Number of active bookkeeping integrations"
  }

  dimension: pct_active_bookkeeping_integrations {
    type: number
    group_label: "Integrations: Accounting"
    sql: ${TABLE}.pct_active_bookkeeping_integrations ;;
    description: ""
  }

  dimension: integrations_accounting_threshold_definition {
    type: string
    group_label: "Integrations: Accounting"
    sql: ${TABLE}.integrations_accounting_threshold_definition ;;
    description: ""
  }

  dimension: integrations_accounting_usage_level {
    type: string
    group_label: "Integrations: Accounting"
    sql: ${TABLE}.integrations_accounting_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_integration_accounting_adopted {
    type: yesno
    group_label: "Integrations: Accounting"
    sql: ${TABLE}.has_integration_accounting_adopted ;;
    description: ""
  }

  dimension: count_active_calendar_integrations {
    label: "Count active Calendar integrations"
    group_label: "Integrations: Calendar"
    type: number
    sql: ${TABLE}.count_active_calendar_integrations ;;
    description: "Number of active calendar integrations"
  }

  dimension: pct_active_calendar_integrations {
    type: number
    group_label: "Integrations: Calendar"
    sql: ${TABLE}.pct_active_calendar_integrations ;;
    description: ""
  }

  dimension: integrations_calendar_threshold_definition {
    type: string
    group_label: "Integrations: Calendar"
    sql: ${TABLE}.integrations_calendar_threshold_definition ;;
    description: ""
  }

  dimension: integrations_calendar_usage_level {
    type: string
    group_label: "Integrations: Calendar"
    sql: ${TABLE}.integrations_calendar_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_integration_calendar_adopted {
    type: yesno
    group_label: "Integrations: Calendar"
    sql: ${TABLE}.has_integration_calendar_adopted ;;
    description: ""
  }

  dimension: count_active_company_communications_integrations {
    label: "Count active Company Communications integrations"
    group_label: "Integrations: Company Comms"
    type: number
    sql: ${TABLE}.count_active_company_communications_integrations ;;
    description: "Number of active company communications integrations"
  }

  dimension: pct_active_company_communications_integrations {
    type: number
    group_label: "Integrations: Company Comms"
    sql: ${TABLE}.pct_active_company_communications_integrations ;;
    description: ""
  }

  dimension: company_communications_integrations_threshold_definition {
    type: string
    group_label: "Integrations: Company Comms"
    sql: ${TABLE}.company_communications_integrations_threshold_definition ;;
    description: ""
  }

  dimension: company_communications_integrations_usage_level {
    type: string
    group_label: "Integrations: Company Comms"
    sql: ${TABLE}.company_communications_integrations_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_integration_company_communications_adopted {
    type: yesno
    group_label: "Integrations: Company Comms"
    sql: ${TABLE}.has_integration_company_communications_adopted ;;
    description: ""
  }

  dimension: count_active_expense_management_integrations {
    label: "Count active Expense Management integrations"
    group_label: "Integrations: Expense Management"
    type: number
    sql: ${TABLE}.count_active_expense_management_integrations ;;
    description: "Number of active expense management integrations"
  }

  dimension: pct_active_expense_management_integrations {
    type: number
    group_label: "Integrations: Expense Management"
    sql: ${TABLE}.pct_active_expense_management_integrations ;;
    description: ""
  }

  dimension: integrations_expense_management_threshold_definition {
    type: string
    group_label: "Integrations: Expense Management"
    sql: ${TABLE}.integrations_expense_management_threshold_definition ;;
    description: ""
  }

  dimension: integrations_expense_management_usage_level {
    type: string
    group_label: "Integrations: Expense Management"
    sql: ${TABLE}.integrations_expense_management_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_integration_expense_management_adopted {
    type: yesno
    group_label: "Integrations: Expense Management"
    sql: ${TABLE}.has_integration_expense_management_adopted ;;
    description: ""
  }

  dimension: count_active_hris_integrations {
    label: "Count active HRIS integrations"
    group_label: "Integrations: HRIS"
    type: number
    sql: ${TABLE}.count_active_hris_integrations ;;
    description: "Number of active HRIS integrations"
  }

  dimension: pct_active_hris_integrations {
    type: number
    group_label: "Integrations: HRIS"
    sql: ${TABLE}.pct_active_hris_integrations ;;
    description: ""
  }

  dimension: integrations_hris_threshold_definition {
    type: string
    group_label: "Integrations: HRIS"
    sql: ${TABLE}.integrations_hris_threshold_definition ;;
    description: ""
  }

  dimension: integrations_hris_usage_level {
    type: string
    group_label: "Integrations: HRIS"
    sql: ${TABLE}.integrations_hris_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_integration_hris_adopted {
    type: yesno
    group_label: "Integrations: HRIS"
    sql: ${TABLE}.has_integration_hris_adopted ;;
    description: ""
  }

  dimension: count_active_sso_integrations {
    label: "Count active SSO integrations"
    group_label: "Integrations: SSO"
    type: number
    sql: ${TABLE}.count_active_sso_integrations ;;
    description: "Number of active SSO integrations"
  }

  dimension: pct_active_sso_integrations {
    type: number
    group_label: "Integrations: SSO"
    sql: ${TABLE}.pct_active_sso_integrations ;;
    description: ""
  }

  dimension: sso_integrations_threshold_definition {
    type: string
    group_label: "Integrations: SSO"
    sql: ${TABLE}.sso_integrations_threshold_definition ;;
    description: ""
  }

  dimension: sso_integrations_usage_level {
    type: string
    group_label: "Integrations: SSO"
    sql: ${TABLE}.sso_integrations_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_sso_integrationso_adopted {
    type: yesno
    group_label: "Integrations: SSO"
    sql: ${TABLE}.has_sso_integrationso_adopted ;;
    description: ""
  }

  dimension: count_active_equity_integrations {
    label: "Count active equity integrations"
    group_label: "Integrations: Equity"
    type: number
    sql: ${TABLE}.count_active_equity_integrations ;;
    description: "Number of active equity integrations"
  }

  dimension: pct_active_equity_integrations {
    type: number
    group_label: "Integrations: Equity"
    sql: ${TABLE}.pct_active_equity_integrations ;;
    description: ""
  }

  dimension: integrations_equity_threshold_definition {
    type: string
    group_label: "Integrations: Equity"
    sql: ${TABLE}.integrations_equity_threshold_definition ;;
    description: ""
  }

  dimension: integrations_equity_usage_level {
    type: string
    group_label: "Integrations: Equity"
    sql: ${TABLE}.integrations_equity_usage_level ;;
    description: ""
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_integration_equity_adopted {
    type: yesno
    group_label: "Integrations: Equity"
    sql: ${TABLE}.has_integration_equity_adopted ;;
    description: ""
  }

  dimension: active_contracts_with_equipment {
    label: "Active contracts with equipment"
    group_label: "Feature: Equipment"
    type: number
    sql: ${TABLE}.active_contracts_with_equipment ;;
    description: "Number of active contracts that have at least one equipment assigned"
  }

  dimension: pct_active_contracts_with_equipment {
    label: "% Active contracts with equipment"
    group_label: "Feature: Equipment"
    type: number
    sql: ${TABLE}.pct_active_contracts_with_equipment ;;
    description: "Ratio of active IC contracts that has at least one equipment assigned out of all IC contracts"
  }

  dimension: equipment_threshold_definition {
    label: "Equipment Threshold Definition"
    group_label: "Feature: Equipment"
    type: string
    sql: ${TABLE}.equipment_threshold_definition ;;
    description: "Definition of equipment threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: equipment_usage_level {
    label: "Equipment Usage Level"
    group_label: "Feature: Equipment"
    type: string
    sql: ${TABLE}.equipment_usage_level ;;
    description: "Usage level of equipment feature - % of active contracts with at least one equipment; no_adoption = 0%; early_adoption <10%; adopted >=10%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_equipment_adopted {
    type: yesno
    group_label: "Feature: Equipment"
    sql: ${TABLE}.has_feature_equipment_adopted ;;
    description: ""
  }

  dimension: count_profiles_w_non_admin_roles_assigned {
    type: number
    group_label: "Feature: Roles"
    sql: ${TABLE}.count_profiles_w_non_admin_roles_assigned ;;
    description: ""
  }

  dimension: pct_profiles_w_non_admin_roles_assigned {
    type: number
    group_label: "Feature: Roles"
    sql: ${TABLE}.pct_profiles_w_non_admin_roles_assigned ;;
    description: ""
  }

  dimension: roles_threshold_definition {
    label: "Roles Threshold Definition"
    group_label: "Feature: Roles"
    type: string
    sql: ${TABLE}.roles_threshold_definition ;;
    description: "Definition of roles threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: roles_usage_level {
    label: "Roles Usage Level"
    group_label: "Feature: Roles"
    type: string
    sql: ${TABLE}.roles_usage_level ;;
    description: "Usage level of roles feature - adopted = 2+ non_admin roles assigned"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_feature_roles_adopted {
    type: yesno
    group_label: "Feature: Roles"
    sql: ${TABLE}.has_feature_roles_adopted ;;
    description: ""
  }

  dimension: count_hris_profiles_eor_equity_enabled {
    label: "Count Active HRIS profiles with EOR equity enabled"
    group_label: "Feature: EOR Equity Service"
    type: number
    sql: ${TABLE}.count_hris_profiles_eor_equity_enabled ;;
    description: "Count HRIS profiles that have EOR equity service enabled."
  }

  dimension: pct_active_hris_profiles_eor_equity_enabled {
    label: "% Active HRIS profiles with EOR equity enabled"
    group_label: "Feature: EOR Equity Service"
    type: number
    sql: ${TABLE}.pct_active_hris_profiles_eor_equity_enabled ;;
    description: "% of active HRIS profiles with EOR equity service enabled."
  }

  dimension: eor_equity_service_threshold_definition {
    label: "Eor Equity Service Threshold Definition"
    group_label: "Feature: EOR Equity Service"
    type: string
    sql: ${TABLE}.eor_equity_service_threshold_definition ;;
    description: "Definition of EOR equity service threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: eor_equity_service_usage_level {
    label: "Eor Equity Service Usage Level"
    group_label: "Feature: EOR Equity Service"
    type: string
    sql: ${TABLE}.eor_equity_service_usage_level ;;
    description: "Usage level of EOR equity service - adopted = Equity servcie is enabled for 5% or more hris profiles, early_adoption =  less than 5% of contracts with equity, no_adoption = 0%"
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_eor_equity_service_adopted {
    type: yesno
    group_label: "Feature: EOR Equity Service"
    sql: ${TABLE}.has_eor_equity_service_adopted ;;
    description: "Flag (T/F) indicating if EOR equity service is adopted by organization."
  }

  dimension: is_org_an_eor_cost_calculator_user {
    type: number
    group_label: "Feature: EOR Cost Calculator"
    sql: ${TABLE}.is_org_an_eor_cost_calculator_user ;;
    description: "Flag (T/F) indicating if the organization uses the EOR cost calculator."
  }

  dimension: eor_cost_calculator_threshold_definition {
    type: string
    group_label: "Feature: EOR Cost Calculator"
    sql: ${TABLE}.eor_cost_calculator_threshold_definition ;;
    description: "Definition of EOR cost calculator usage threshold. Useful for tracking changes over time."
  }

  dimension: eor_cost_calculator_usage_level {
    type: string
    group_label: "Feature: EOR Cost Calculator"
    sql: ${TABLE}.eor_cost_calculator_usage_level ;;
    description: "Usage level of EOR cost calculator - high = actively used, moderate = occasionally used, low = rarely used, none = not used."
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_eor_cost_calculator_adopted {
    type: yesno
    group_label: "Feature: EOR Cost Calculator"
    sql: ${TABLE}.has_eor_cost_calculator_adopted ;;
    description: "Flag (T/F) indicating if the EOR cost calculator has been adopted by the organization."
  }

  dimension: pct_ic_profiles_w_ongoing_approved_advance {
    type: number
    group_label: "Feature: Deel Advance"
    sql: ${TABLE}.pct_ic_profiles_w_ongoing_approved_advance ;;
    description: "% of IC profiles with ongoing approved advance requests."
  }

  dimension: deel_advance_threshold_definition {
    type: string
    group_label: "Feature: Deel Advance"
    sql: ${TABLE}.deel_advance_threshold_definition ;;
    description: "Definition of Deel advance usage threshold. Helps in analyzing trends and policy changes over time."
  }

  dimension: deel_advance_usage_level {
    type: string
    group_label: "Feature: Deel Advance"
    sql: ${TABLE}.deel_advance_usage_level ;;
    description: "Usage level of Deel advance - high = frequently used, moderate = occasionally used, low = rarely used, none = not used."
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_deel_advance_adopted {
    type: yesno
    group_label: "Feature: Deel Advance"
    sql: ${TABLE}.has_deel_advance_adopted ;;
    description: "Flag (T/F) indicating if the organization has adopted Deel advance."
  }

  dimension: count_custom_reports_30d {
    type: number
    group_label: "Feature: Deel HR Custom Reports"
    sql: ${TABLE}.count_custom_reports_30d ;;
    description: "Count of custom reports generated by the organization in the past 30 days."
  }

  dimension: deel_hr_custom_reports_threshold_definition {
    type: string
    group_label: "Feature: Deel HR Custom Reports"
    sql: ${TABLE}.deel_hr_custom_reports_threshold_definition ;;
    description: "Definition of Deel HR custom reports usage threshold. Useful for tracking report generation trends."
  }

  dimension: deel_hr_custom_reports_usage_level {
    type: string
    group_label: "Feature: Deel HR Custom Reports"
    sql: ${TABLE}.deel_hr_custom_reports_usage_level ;;
    description: "Usage level of Deel HR custom reports - high = frequent use, moderate = occasional use, low = rare use, none = not used."
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_deel_hr_custom_reports_adopted {
    type: yesno
    group_label: "Feature: Deel HR Custom Reports"
    sql: ${TABLE}.has_deel_hr_custom_reports_adopted ;;
    description: "Flag (T/F) indicating if the organization has adopted Deel HR custom reports."
  }

  dimension: pct_orgs_w_autobilling {
    type: number
    group_label: "Feature: Automated billing"
    sql: ${TABLE}.pct_orgs_w_autobilling ;;
    description: "% of organizations using automated billing."
  }

  dimension: client_payment_automated_billing_threshold_definition {
    type: string
    group_label: "Feature: Automated billing"
    sql: ${TABLE}.client_payment_automated_billing_threshold_definition ;;
    description: "Definition of automated billing threshold. Useful for assessing adoption trends."
  }

  dimension: client_payment_automated_billing_usage_level {
    type: string
    group_label: "Feature: Automated billing"
    sql: ${TABLE}.client_payment_automated_billing_usage_level ;;
    description: "Usage level of automated billing - high = fully automated, moderate = partially automated, low = minimal automation, none = manual only."
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_client_payment_automated_billing_adopted {
    type: yesno
    group_label: "Feature: Automated billing"
    sql: ${TABLE}.has_client_payment_automated_billing_adopted ;;
    description: "Flag (T/F) indicating if the organization has adopted automated billing."
  }

  dimension: pct_orgs_w_prefunded_balance {
    type: number
    group_label: "Feature: Prefunding"
    sql: ${TABLE}.pct_orgs_w_prefunded_balance ;;
    description: "% of organizations maintaining a prefunded balance."
  }

  dimension: client_payment_prefunding_threshold_definition {
    type: string
    group_label: "Feature: Prefunding"
    sql: ${TABLE}.client_payment_prefunding_threshold_definition ;;
    description: "Definition of client payment prefunding threshold. Useful for monitoring prefunding trends."
  }

  dimension: client_payment_prefunding_usage_level {
    type: string
    group_label: "Feature: Prefunding"
    sql: ${TABLE}.client_payment_prefunding_usage_level ;;
    description: "Usage level of client payment prefunding - high = consistently prefunded, moderate = occasionally prefunded, low = rarely prefunded, none = no prefunding."
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_client_payment_prefunding_adopted {
    type: yesno
    group_label: "Feature: Prefunding"
    sql: ${TABLE}.has_client_payment_prefunding_adopted ;;
    description: "Flag (T/F) indicating if the organization has adopted client payment prefunding."
  }

  dimension: pct_active_gp_contracts_w_expenses {
    type: number
    group_label: "Feature: GP Expenses"
    sql: ${TABLE}.pct_active_gp_contracts_w_expenses ;;
    description: "% of active GP contracts with expenses."
  }

  dimension: gp_expenses_threshold_definition {
    type: string
    group_label: "Feature: GP Expenses"
    sql: ${TABLE}.gp_expenses_threshold_definition ;;
    description: "Definition of GP expenses threshold. Useful for tracking historical trends."
  }

  dimension: gp_expenses_usage_level {
    type: string
    group_label: "Feature: GP Expenses"
    sql: ${TABLE}.gp_expenses_usage_level ;;
    description: "Usage level of GP expenses - high = significant expenses, moderate = moderate expenses, low = minimal expenses, none = no expenses."
    html: {% if value == 'no_adoption' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'early_adoption' %}
    <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'adopted' %}
    <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% endif %}
    ;;
  }

  dimension: has_gp_expenses_adopted {
    type: yesno
    group_label: "Feature: GP Expenses"
    sql: ${TABLE}.has_gp_expenses_adopted ;;
    description: "Flag (T/F) indicating if the organization has adopted GP expenses."
  }

  dimension: deel_it_threshold_definition {
    group_label: "Product: Deel IT"
    type: string
    sql: ${TABLE}.deel_it_threshold_definition ;;
    description: "Definition of Deel IT threshold. Useful for tracking historical trends."
  }

  dimension: deel_it_usage_level {
    group_label: "Product: Deel IT"
    label: "Deel IT Usage Level"
    type: string
    sql: ${TABLE}.deel_it_usage_level ;;
    description: "Usage level of Deel IT (enabled / not enabled)."
  }

  # dimension: has_deel_it_adopted {
  #   group_label: "Product: Deel IT"
  #   label: "Has Deel IT Adopted"
  #   type: yesno
  #   sql: ${TABLE}.has_deel_it_adopted ;;
  #   description: "Flag (T/F) indicating if the organization has enabled Deel IT."
  # }

  dimension: is_deel_it_enabled {
    group_label: "Product: Deel IT"
    label: "Is Deel IT Enabled"
    type: number
    sql: ${TABLE}.is_deel_it_enabled ;;
    description: "Flag (1/0) indicating if the organization has enabled Deel IT."
  }

  dimension: deel_advocate_threshold_definition {
    group_label: "Feature: Deel Advocate"
    label: "Deel Advocate Threshold Definition"
    type: string
    sql: ${TABLE}.deel_advocate_threshold_definition ;;
    description: "Definition of Deel Advocate threshold. Useful for tracking historical trends."
  }

  dimension: deel_advocate_usage_level {
    group_label: "Feature: Deel Advocate"
    label: "Deel Advocate Usage Level"
    type: string
    sql: ${TABLE}.deel_advocate_usage_level ;;
    description: "Usage level of Deel Advocate (adopted / not adopted)."
  }

  dimension: has_deel_advocate_adopted {
    group_label: "Feature: Deel Advocate"
    label: "Has Deel Advocate Adopted"
    type: yesno
    sql: ${TABLE}.has_deel_advocate_adopted ;;
    description: "Flag (T/F) indicating if the organization is a Deel Advocate."
  }

  dimension: is_org_deel_advocate {
    group_label: "Feature: Deel Advocate"
    label: "Is Organization a Deel Advocate"
    type: number
    sql: ${TABLE}.is_org_deel_advocate ;;
    description: "Flag (1/0) indicating if the organization is a Deel Advocate."
  }

  dimension: points_feature_workflows {
    label: "Points Feature Workflows"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_workflows ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_deel_hr_org_structure {
    label: "Points Feature Org Structure"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_deel_hr_org_structure ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_deel_hr {
    label: "Points Feature Deel Hr"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_deel_hr ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_roles {
    label: "Points Feature Roles"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_roles ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_equipment {
    label: "Points Feature Equipment"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_equipment ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_autopay {
    label: "Points Feature Autopay"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_autopay ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_documents {
    label: "Points Feature Documents"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_documents ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_travel_insurance {
    label: "Points Feature Travel Insurance"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_travel_insurance ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_background_check {
    label: "Points Feature Background Check"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_background_check ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_expenses {
    label: "Points Feature Expenses"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_expenses ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_equity {
    label: "Points Feature Equity"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_equity ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_time_off {
    label: "Points Feature Time Off"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_time_off ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_custom_field {
    label: "Points Feature Custom Field"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_custom_field ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_benefits {
    label: "Points Feature Benefits"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_benefits ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_misclassification_assessment {
    label: "Points Feature Misclassification Assessment"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_misclassification_assessment ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_deel_ai {
    label: "Points Feature Deel Ai"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_deel_ai ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_feature_peo_autopayroll {
    label: "Points Feature Peo Autopayroll"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_feature_peo_autopayroll ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_eor_equity_service {
    type: number
    group_label: "Points - features"
    sql: ${TABLE}.points_eor_equity_service ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_eor_cost_calculator {
    type: number
    group_label: "Points - features"
    sql: ${TABLE}.points_eor_cost_calculator ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_deel_advance {
    type: number
    group_label: "Points - features"
    sql: ${TABLE}.points_deel_advance ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_deel_hr_custom_reports {
    type: number
    group_label: "Points - features"
    sql: ${TABLE}.points_deel_hr_custom_reports ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_client_payment_automated_billing {
    type: number
    group_label: "Points - features"
    sql: ${TABLE}.points_client_payment_automated_billing ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_client_payment_prefunding {
    type: number
    group_label: "Points - features"
    sql: ${TABLE}.points_client_payment_prefunding ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_gp_expenses {
    type: number
    group_label: "Points - features"
    sql: ${TABLE}.points_gp_expenses ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_deel_advocate {
    type: number
    group_label: "Points - features"
    sql: ${TABLE}.points_deel_advocate ;;
    description: "Points granted for CSMs due to feature adoption."
  }

  dimension: points_engagement_stakeholder_seniority_finance {
    label: "Points Engagement Stakeholder Seniority Finance"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_engagement_stakeholder_seniority_finance ;;
    description: "Points granted for CSMs for finance client's stakeholder seniority level."
  }

  dimension: points_engagement_stakeholder_seniority_hr {
    label: "Points Engagement Stakeholder Seniority Hr"
    group_label: "Points - features"
    type: number
    sql: ${TABLE}.points_engagement_stakeholder_seniority_hr ;;
    description: "Points granted for CSMs for HR client's stakeholder seniority level."
  }

  dimension: points_product_gp {
    label: "Points Product Gp"
    group_label: "Points - products"
    type: number
    sql: ${TABLE}.points_product_gp ;;
    description: "Points granted for CSMs due to product adoption."
  }

  dimension: points_product_eor {
    label: "Points Product Eor"
    group_label: "Points - products"
    type: number
    sql: ${TABLE}.points_product_eor ;;
    description: "Points granted for CSMs due to product adoption."
  }

  dimension: points_product_peo {
    label: "Points Product Peo"
    group_label: "Points - products"
    type: number
    sql: ${TABLE}.points_product_peo ;;
    description: "Points granted for CSMs due to product adoption."
  }

  dimension: points_product_ic {
    label: "Points Product Ic"
    group_label: "Points - products"
    type: number
    sql: ${TABLE}.points_product_ic ;;
    description: "Points granted for CSMs due to product adoption."
  }

  dimension: points_product_ic_shielded {
    label: "Points Product Ic Shielded"
    group_label: "Points - products"
    type: number
    sql: ${TABLE}.points_product_ic_shielded ;;
    description: "Points granted for CSMs due to product adoption"
  }

  dimension: points_product_eor_with_mobility {
    label: "Points Product Eor with Mobility"
    group_label: "Points - products"
    type: number
    sql: ${TABLE}.points_product_eor_with_mobility ;;
    description: "Points granted for CSMs due to product adoption."
  }

  dimension: points_product_hourly_eor {
    label: "Points Product Hourly Eor"
    group_label: "Points - products"
    type: number
    sql: ${TABLE}.points_product_hourly_eor ;;
    description: "Points granted for CSMs due to product adoption."
  }

  dimension: points_product_org_entities {
    label: "Points Product Org Entities"
    group_label: "Points - products"
    type: number
    sql: ${TABLE}.points_product_org_entities ;;
    description: "Points granted for CSMs due to product adoption."
  }

  dimension: points_product_deel_it {
    label: "Points Product Deel IT"
    group_label: "Points - products"
    type: number
    sql: ${TABLE}.points_product_deel_it ;;
    description: "Points granted for CSMs due to product adoption."
  }

  dimension: points_integration_ats {
    label: "Points Integration Ats"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_ats ;;
    description: "Points granted for CSMs due to integration adoption."
  }

  dimension: points_integration_bookkeeping {
    label: "Points Integration Bookkeeping"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_bookkeeping ;;
    description: ""
  }

  dimension: points_integration_calendar {
    label: "Points Integration Calendar"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_calendar ;;
    description: "Points granted for CSMs due to integration adoption."
  }

  dimension: points_integration_company_communications {
    label: "Points Integration Company Communications"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_company_communications ;;
    description: "Points granted for CSMs due to integration adoption."
  }

  dimension: points_integration_expense_management {
    label: "Points Integration Expense Management"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_expense_management ;;
    description: "Points granted for CSMs due to integration adoption."
  }

  dimension: points_integration_hris {
    label: "Points Integration Hris"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_hris ;;
    description: "Points granted for CSMs due to integration adoption."
  }

  dimension: points_integration_deel_engage {
    label: "Points Integration Deel Engage"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_deel_engage ;;
    description: "Points granted for CSMs due to integration adoption."
  }

  dimension: points_integration_sso {
    label: "Points Integration Sso"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_sso ;;
    description: "Points granted for CSMs due to integration adoption."
  }

  dimension: points_integration_equity {
    label: "Points Integration Equity"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_equity ;;
    description: "Points granted for CSMs due to integration adoption."
  }

  dimension: points_integration_api {
    label: "Points Integration API"
    group_label: "Points - integrations"
    type: number
    sql: ${TABLE}.points_integration_api ;;
    description: "Points granted for CSM due to API integration adoption."
  }

  dimension: points_eor_bundle {
    type: number
    group_label: "Points - bundles"
    sql: ${TABLE}.points_eor_bundle ;;
    description: "Points granted for CSMs for adopting a following EOR product bundle: EOR contracts + EOR Expenses + EOR Benefits + Deel AI + Deel HR Org Chart + Deel HR Time Off"
  }

  dimension: points_ic_bundle {
    type: number
    group_label: "Points - bundles"
    sql: ${TABLE}.points_ic_bundle ;;
    description: "Points granted for CSMs for adopting a following IC product bundle: IC contracts + Deel AI + Deel HR Org Chart + Deel HR Time Off + Deel HR"
  }

  dimension: points_deelhr_bundle {
    type: number
    group_label: "Points - bundles"
    sql: ${TABLE}.points_deelhr_bundle ;;
    description: "Points granted for CSMs for adopting a following Deel HR product bundle: Deel HR + Deel HR Time Off + Deel HR Org Structure + Deel HR Custom Fields"
  }

  dimension: feature_points {
    label: "Feature Points"
    group_label: "Points - aggregated"
    type: number
    sql: ${TABLE}.feature_points ;;
    description: "Part of CSM scoring system; sum of points from all tracked features"
  }

  dimension: bundle_points {
    label: "Bundle Points"
    group_label: "Bundle Points"
    type: number
    sql: ${TABLE}.bundle_points ;;
    description: "Points collected for adopting product bundles."
  }

  dimension: engagement_points {
    label: "Engagement Points"
    group_label: "Points - aggregated"
    type: number
    sql: ${TABLE}.engagement_points ;;
    description: "Part of CSM scoring system - 1 engagement item = 1 point; sum of points from all engagement items"
  }

  dimension: product_points {
    label: "Product Points"
    group_label: "Points - aggregated"
    type: number
    sql: ${TABLE}.product_points ;;
    description: "Part of CSM scoring system; sum of points from all tracked products"
  }

  dimension: integration_points {
    label: "Integration Points"
    group_label: "Points - aggregated"
    type: number
    sql: ${TABLE}.integration_points ;;
    description: "Part of CSM scoring system; sum of points from all tracked integrations"
  }

  dimension: total_points {
    label: "Total Points"
    group_label: "Points - aggregated"
    type: number
    sql: ${TABLE}.total_points ;;
    description: "Part of CSM scoring system - sum of feature, product and integration points"
  }

  dimension: golden_threshold {
    label: "Golden Threshold"
    group_label: "Points - aggregated"
    type: number
    sql: ${TABLE}.golden_threshold ;;
    description: "Number of points required to reach golden status."
  }

  dimension: is_golden_organization {
    label: "Is Golden Organization"
    type: yesno
    sql: ${TABLE}.is_golden_organization ;;
    description: "Flag (T/F) indicating if an organization is Golden organization."
    html: {% if value == 'No' %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value == 'Yes' %}
    <b><p style="color: #FFD700; font-size:100%; text-align:center">🟡 {{ rendered_value }}</p></b>
    {% endif %}
    ;;
  }

#}

}
