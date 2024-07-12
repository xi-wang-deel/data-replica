view: golden_deel_history {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.golden_deel_history
    -- if prod -- analytics.dbt_product.golden_deel_history
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/20/23;;
## Updated date:02/01/24;;
## Description: This model aims to track historical changes in Golden Deel model.

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: golden_deel_history_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.golden_deel_history_id ;;
    description: "ID indicating a record for a specific organization at a specific timestamp."
  }

  dimension: organization_id {
    type: string
    label: "Organization ID"
    group_label: "Organization details"
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: legal_company_name_clean {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.legal_company_name_clean ;;
    description: "Clean legal name of an organization"
  }

  dimension: organization_admin_emails {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.organization_admin_emails ;;
    description: "List of admin emails from an organization"
  }

  dimension: company_size_segment {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment from salesforce"
  }

  dimension: company_segment {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.company_segment ;;
    description: "Company segment from salesforce"
  }

  dimension: account_csm_segment {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.account_csm_segment ;;
    description: "CSM segment from salesforce"
  }

  dimension: industry {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.industry ;;
    description: "Company industry from salesforce"
  }

  dimension_group: observed_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      day_of_week,
      day_of_week_index,
      day_of_month
    ]
    sql: ${TABLE}.observed_at ;;
    description: "Timestamp when record was observed"
  }


  dimension: csm {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.csm ;;
    description: "CSM name"
  }

  dimension: csm_journey {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.csm_journey ;;
    description: "The account's csm journey which is a filter between Escalations Only / CSM Owned accounts"
  }

  dimension: is_organization_churned {
    type: yesno
    group_label: "Organization details"
    sql: ${TABLE}.is_organization_churned ;;
    description: "Flag (T/F) is organization churned"
  }

  dimension: workflows_usage_level {
    type: string
    group_label: "Feature: Workflows"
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

  dimension: org_chart_usage_level {
    type: string
    group_label: "Feature: Org Chart"
    sql: ${TABLE}.org_chart_usage_level ;;
    description: "Usage level of org chart feature - % active workers with direct manager assigned; definition comes from deel_hr_activation; no_adoption <85%; adopted >=85%"
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: deel_hr_usage_level {
    type: string
    group_label: "Feature: Deel HR"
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

  dimension: roles_usage_level {
    type: string
    group_label: "Feature: Roles"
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

  dimension: equipment_usage_level {
    type: string
    group_label: "Feature: Equipment"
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

  dimension: autopay_usage_level {
    type: string
    group_label: "Feature: Autopay"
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

  dimension: documents_usage_level {
    type: string
    group_label: "Feature: Documents"
    sql: ${TABLE}.documents_usage_level ;;
    description: "Usage level of documents feature - % of active contracts with document engagement (submission, signature, acknowledgement) in the last 180 days; no_adoption = 0%; early_adoption <2%; adopted >=2%"
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: travel_insurance_usage_level {
    type: string
    group_label: "Feature: Travel Insurance"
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

  dimension: background_check_usage_level {
    type: string
    group_label: "Feature: Background Check"
    sql: ${TABLE}.background_check_usage_level ;;
    description: "Usage level of background check feature - number of active contracts with performed background check; no_adoption = 0; adopted >0"
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: expenses_usage_level {
    type: string
    group_label: "Feature: Expenses"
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

  dimension: equity_usage_level {
    type: string
    group_label: "Feature: Equity"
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

  dimension: time_off_usage_level {
    type: string
    group_label: "Feature: Time Off"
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

  dimension: custom_field_usage_level {
    type: string
    group_label: "Feature: Custom Field"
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

  dimension: benefits_usage_level {
    type: string
    group_label: "Feature: Benefits"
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

  dimension: misclassification_assessment_usage_level {
    type: string
    group_label: "Feature: Misclassification Assessment"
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

  dimension: deel_ai_usage_level {
    type: string
    group_label: "Feature: Deel AI"
    sql: ${TABLE}.deel_ai_usage_level ;;
    description: "Usage level of deel AI feature - number of unique conversations with Deel AI; adopted = at least 5 conversations in the last 30 days or 15 conversations in the last 90 days; early_adoption = at least one conversation in the last 90 days; no_adoption = 0 conversations"
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: referral_made_usage_level {
    type: string
    group_label: "Engagement: Referrals"
    sql: ${TABLE}.referral_made_usage_level ;;
    description: "Usage level of referrals made - number of valid referrals made by client profile; adopted = at least 1 referral made in the last 6 months"
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: referral_closed_usage_level {
    type: string
    group_label: "Engagement: Referrals"
    sql: ${TABLE}.referral_closed_usage_level ;;
    description: "Usage level of referrals closed - number of successfully closed referrals made by client profile; adopted = at least 1 successfully closed referral in the last 6 months"
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: stakeholder_seniority_level_finance_usage_level  {
    type: string
    group_label: "Engagement: Stakeholder Seniority Level"
    sql: ${TABLE}.stakeholder_seniority_level_finance_usage_level  ;;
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

  dimension: stakeholder_seniority_level_hr_usage_level {
    type: string
    group_label: "Engagement: Stakeholder Seniority Level"
    sql: ${TABLE}.stakeholder_seniority_level_hr_usage_level ;;
    description: "Usage level of deel AI feature - number of unique conversations with Deel AI; adopted = at least 5 conversations in the last 30 days or 15 conversations in the last 90 days; early_adoption = at least one conversation in the last 90 days; no_adoption = 0 conversations"
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: workflows_threshold_definition {
    type: string
    group_label: "Feature: Workflows"
    sql: ${TABLE}.workflows_threshold_definition ;;
    description: "Definition of workflows threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: org_chart_threshold_definition {
    type: string
    group_label: "Feature: Org Chart"
    sql: ${TABLE}.org_chart_threshold_definition ;;
    description: "Definition of org_chart threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: deel_hr_threshold_definition {
    type: string
    group_label: "Feature: Deel HR"
    sql: ${TABLE}.deel_hr_threshold_definition ;;
    description: "Definition of deel_hr threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: roles_threshold_definition {
    type: string
    group_label: "Feature: Roles"
    sql: ${TABLE}.roles_threshold_definition ;;
    description: "Definition of roles threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: equipment_threshold_definition {
    type: string
    group_label: "Feature: Equipment"
    sql: ${TABLE}.equipment_threshold_definition ;;
    description: "Definition of equipment threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: autopay_threshold_definition {
    type: string
    group_label: "Feature: Autopay"
    sql: ${TABLE}.autopay_threshold_definition ;;
    description: "Definition of autopay threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: documents_threshold_definition {
    type: string
    group_label: "Feature: Documents"
    sql: ${TABLE}.documents_threshold_definition ;;
    description: "Definition of documents threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: travel_insurance_threshold_definition {
    type: string
    group_label: "Feature: Travel Insurance"
    sql: ${TABLE}.travel_insurance_threshold_definition ;;
    description: "Definition of travel_insurance threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: background_check_threshold_definition {
    type: string
    group_label: "Feature: Background Check"
    sql: ${TABLE}.background_check_threshold_definition ;;
    description: "Definition of background_check threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: expenses_threshold_definition {
    type: string
    group_label: "Feature: Expenses"
    sql: ${TABLE}.expenses_threshold_definition ;;
    description: "Definition of expenses threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: equity_threshold_definition {
    type: string
    group_label: "Feature: Equity"
    sql: ${TABLE}.equity_threshold_definition ;;
    description: "Definition of equity threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: time_off_threshold_definition {
    type: string
    group_label: "Feature: Time Off"
    sql: ${TABLE}.time_off_threshold_definition ;;
    description: "Definition of time off threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: custom_field_threshold_definition {
    type: string
    group_label: "Feature: Custom Field"
    sql: ${TABLE}.custom_field_threshold_definition ;;
    description: "Definition of custom field threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: benefits_threshold_definition {
    type: string
    group_label: "Feature: Benefits"
    sql: ${TABLE}.benefits_threshold_definition ;;
    description: "Definition of benefits threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: misclassification_assessment_threshold_definition {
    type: string
    group_label: "Feature: Misclassification Assessment"
    sql: ${TABLE}.misclassification_assessment_threshold_definition ;;
    description: "Definition of misclassification threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: deel_ai_threshold_definition {
    type: string
    group_label: "Feature: Deel AI"
    sql: ${TABLE}.deel_ai_threshold_definition ;;
    description: "Definition of deel AI threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: referral_made_definition {
    type: string
    group_label: "Engagement: Referrals"
    sql: ${TABLE}.referral_made_definition ;;
    description: "Definition of referral made threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: referral_closed_definition {
    type: string
    group_label: "Engagement: Referrals"
    sql: ${TABLE}.referral_closed_definition ;;
    description: "Definition of referral closed threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: stakeholder_seniority_level_finance_definition {
    type: string
    group_label: "Engagement: Stakeholder Seniority Level"
    sql: ${TABLE}.stakeholder_seniority_level_finance_definition ;;
    description: "Definition of finance stakeholder seniority level threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: stakeholder_seniority_level_hr_definition {
    type: string
    group_label: "Engagement: Stakeholder Seniority Level"
    sql: ${TABLE}.stakeholder_seniority_level_hr_definition ;;
    description: "Definition of HR stakeholder seniority level threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: active_ic_contracts {
    type: number
    label: "Active IC contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_ic_contracts ;;
    description: "Number of currently active IC contracts"
  }

  dimension: active_gp_contracts {
    type: number
    label: "Active GP contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_gp_contracts ;;
    description: "Number of currently active GP contracts"
  }

  dimension: active_hris_contracts {
    type: number
    label: "Active HRIS contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_hris_contracts ;;
    description: "Number of currently active HRIS contracts"
  }

  dimension: active_eor_contracts {
    type: number
    label: "Active EOR contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_eor_contracts ;;
    description: "Number of currently active EOR contracts"
  }

  dimension: active_peo_contracts {
    type: number
    label: "Active PEO contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_peo_contracts ;;
    description: "Number of currently active PEO contracts"
  }

  dimension: active_ic_milestone_contracts {
    type: number
    label: "Active IC Milestone contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_ic_milestone_contracts ;;
    description: "Number of active IC milestone contracts"
  }

  dimension: active_ic_fixed_contracts {
    type: number
    label: "Active IC Fixed contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_ic_fixed_contracts ;;
    description: "Number of active IC fixed contracts"
  }

  dimension: active_ic_payg_contracts {
    type: number
    label: "Active IC Payg contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_ic_payg_contracts ;;
    description: "Number of active IC payg contracts"
  }

  dimension: active_ic_shielded_contracts {
    type: number
    label: "Active IC Shielded contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_ic_shielded_contracts ;;
    description: "Number of active IC shielded contracts"
  }

  dimension: total_active_contracts {
    type: number
    label: "Total active contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.total_active_contracts ;;
    description: "Number of currently active contracts of all types"
  }

  dimension: active_eor_contracts_with_mobility {
    type: number
    label: "Active EOR contracts with mobility"
    group_label: "Active contracts"
    sql: ${TABLE}.active_eor_contracts_with_mobility ;;
    description: "Number of active EOR contracts with mobility"
  }

  dimension: active_contracts_with_premium {
    type: number
    label: "Active IC Premium contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_contracts_with_premium ;;
    description: "Number of active IC premium contracts"
  }

  dimension: active_hourly_eor_contracts {
    type: number
    label: "Active EOR hourly contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_hourly_eor_contracts ;;
    description: "Number of active EOR contracts with hourly reporting"
  }

  dimension: count_entities {
    type: number
    label: "Number of entities"
    group_label: "Organization details"
    sql: ${TABLE}.count_entities ;;
    description: "Number of organization's entities"
  }

  dimension: count_made_referrals {
    type: number
    label: "Number of referrals made"
    group_label: "Engagement: Referrals"
    sql: ${TABLE}.count_made_referrals ;;
    description: "Number of valid referrals made by clients"
  }

  dimension: count_closed_referrals {
    type: number
    label: "Number of referrals closed"
    group_label: "Engagement: Referrals"
    sql: ${TABLE}.count_closed_referrals ;;
    description: "Number of valid closed referrals made by clients (deal was successful)"
  }

  dimension: count_active_ats_integrations {
    type: number
    label: "Count active ATS integrations"
    group_label: "Integrations"
    sql: ${TABLE}.count_active_ats_integrations ;;
    description: "Number of active ATS integrations"
  }

  dimension: count_active_bookkeeping_integrations {
    type: number
    label: "Count active Bookkeeping integrations"
    group_label: "Integrations"
    sql: ${TABLE}.count_active_bookkeeping_integrations ;;
    description: "Number of active bookkeeping integrations"
  }

  dimension: count_active_calendar_integrations {
    type: number
    label: "Count active Calendar integrations"
    group_label: "Integrations"
    sql: ${TABLE}.count_active_calendar_integrations ;;
    description: "Number of active calendar integrations"
  }

  dimension: count_active_company_communications_integrations {
    type: number
    label: "Count active Company Communications integrations"
    group_label: "Integrations"
    sql: ${TABLE}.count_active_company_communications_integrations ;;
    description: "Number of active company communications integrations"
  }

  dimension: count_active_expense_management_integrations {
    type: number
    label: "Count active Expense Management integrations"
    group_label: "Integrations"
    sql: ${TABLE}.count_active_expense_management_integrations ;;
    description: "Number of active expense management integrations"
  }

  dimension: count_active_hris_integrations {
    type: number
    label: "Count active HRIS integrations"
    group_label: "Integrations"
    sql: ${TABLE}.count_active_hris_integrations ;;
    description: "Number of active HRIS integrations"
  }

  dimension: count_active_sso_integrations {
    type: number
    label: "Count active SSO integrations"
    group_label: "Integrations"
    sql: ${TABLE}.count_active_sso_integrations ;;
    description: "Number of active SSO integrations"
  }

  dimension: count_active_equity_integrations {
    type: number
    label: "Count active equity integrations"
    group_label: "Integrations"
    sql: ${TABLE}.count_active_equity_integrations ;;
    description: "Number of active equity integrations"
  }

  dimension: count_active_time_tracking_integrations {
    type: number
    label: "Count active time tracking integrations"
    group_label: "Integrations"
    sql: ${TABLE}.count_active_time_tracking_integrations ;;
    description: "Number of active time tracking integrations"
  }

  dimension: total_active_workflows_per_org {
    type: number
    label: "Total active workflows per org"
    group_label: "Feature: Workflows"
    sql: ${TABLE}.total_active_workflows_per_org ;;
    description: "Number of currently active workflows per organization"
  }

  dimension: active_contracts_with_equipment {
    type: number
    label: "Active contracts with equipment"
    group_label: "Feature: Equipment"
    sql: ${TABLE}.active_contracts_with_equipment ;;
    description: "Number of currently active contracts that have at least one equipment assigned"
  }

  dimension: active_contracts_with_autopay {
    type: number
    label: "Active contracts with autopay"
    group_label: "Feature: Autopay"
    sql: ${TABLE}.active_contracts_with_autopay ;;
    description: "Number of currently active contracts that have at least one autopay invoice"
  }

  dimension: active_contracts_with_documents {
    type: number
    label: "Active contracts with documents"
    group_label: "Feature: Documents"
    sql: ${TABLE}.active_contracts_with_documents ;;
    description: "Number of currently active contracts that engaged with document feature (signature, acknowledgement, submission) in the last 180 days"
  }

  dimension: active_contracts_with_travel_insurance {
    type: number
    group_label: "Feature: Travel Insurance"
    sql: ${TABLE}.active_contracts_with_travel_insurance ;;
    description: "Number of active contracts with travel insurance"
  }

  dimension: active_contracts_with_background_check {
    type: number
    group_label: "Feature: Background Check"
    sql: ${TABLE}.active_contracts_with_background_check ;;
    description: "Number of active contracts that have background check done"
  }

  dimension: active_contracts_with_expenses {
    type: number
    group_label: "Feature: Expenses"
    sql: ${TABLE}.active_contracts_with_expenses ;;
    description: "Number of active contracts that have expenses in last 3 months"
  }

  dimension: active_contracts_with_equity {
    type: number
    group_label: "Feature: Equity"
    sql: ${TABLE}.active_contracts_with_equity ;;
    description: "Number of active contracts that have equity tracked"
  }

  dimension: active_contracts_with_time_off {
    type: number
    group_label: "Feature: Time Off"
    sql: ${TABLE}.active_contracts_with_time_off ;;
    description: "Number of active contracts that have time off request submitted"
  }

  dimension: profiles_with_org_admin_role {
    type: number
    group_label: "Feature: Roles"
    sql: ${TABLE}.profiles_with_org_admin_role ;;
    description: "Number of profiles with org_admin role assigned"
  }

  dimension: profiles_with_team_admin_role {
    type: number
    group_label: "Feature: Roles"
    sql: ${TABLE}.profiles_with_team_admin_role ;;
    description: "Number of non org_admin profiles with team_admin role assigned"
  }

  dimension: profiles_with_non_admin_role {
    type: number
    group_label: "Feature: Roles"
    sql: ${TABLE}.profiles_with_non_admin_role ;;
    description: "Number of non org_admin and team_admin profiles with any other role assigned"
  }

  dimension: active_workers_using_custom_fields_with_value {
    type: number
    group_label: "Feature: Custom Field"
    sql: ${TABLE}.active_workers_using_custom_fields_with_value ;;
    description: "Number of active workers using custom field with value"
  }

  dimension: active_contracts_with_benefits {
    type: number
    group_label: "Feature: Benefits"
    sql: ${TABLE}.active_contracts_with_benefits ;;
    description: "Number of active contracts enrolled to any benefit"
  }

  dimension: active_contracts_with_misclassification_assessment {
    type: number
    group_label: "Feature: Misclassification Assessment"
    sql: ${TABLE}.active_contracts_with_misclassification_assessment ;;
    description: "Number of active contracts with misclassification assessment in the last 12 months"
  }

  dimension: deel_ai_conversations_last_30_days {
    type: number
    group_label: "Feature: Deel AI"
    sql: ${TABLE}.deel_ai_conversations_last_30_days ;;
    description: "Number of Deel AI conversations in the last 30 days"
  }

  dimension: deel_ai_conversations_last_90_days {
    type: number
    group_label: "Feature: Deel AI"
    sql: ${TABLE}.deel_ai_conversations_last_90_days ;;
    description: "Number of Deel AI conversations in the last 90 days"
  }

  dimension: pct_active_contracts_with_equipment {
    type: number
    label: "% Active contracts with equipment"
    group_label: "Feature: Equipment"
    sql: ${TABLE}.pct_active_contracts_with_equipment ;;
    value_format_name: percent_2
    description: "Ratio of currently active contracts that has at least one equipment assigned out of all active contracts"
  }

  dimension: pct_active_contracts_with_autopay {
    type: number
    label: "% Active contracts with autopay"
    group_label: "Feature: Autopay"
    sql: ${TABLE}.pct_active_contracts_with_autopay ;;
    value_format_name: percent_2
    description: "Ratio of currently active contracts that have at least one autopay invoice out of all active IC and EOR contracts"
  }

  dimension: pct_active_contracts_with_documents {
    type: number
    label: "% Active contracts with documents"
    group_label: "Feature: Documents"
    sql: ${TABLE}.pct_active_contracts_with_documents ;;
    value_format_name: percent_2
    description: "Ratio of currently active contracts that engaged with document feature (signature, acknowledgement, submission) out of all active contracts"
  }

  dimension: pct_active_contracts_with_travel_insurance {
    type: number
    label: "% Active contracts with travel insurance"
    group_label: "Feature: Travel Insurance"
    sql: ${TABLE}.pct_active_contracts_with_travel_insurance ;;
    value_format_name: percent_2
    description: "Ratio of active EOR and IC shielded contracts that have travel insurance out of all active EOR and IC shielded contracts"
  }

  dimension: pct_active_contracts_with_expenses {
    type: number
    label: "% Active contracts with expenses"
    group_label: "Feature: Expenses"
    sql: ${TABLE}.pct_active_contracts_with_expenses ;;
    value_format_name: percent_2
    description: "Ratio of active EOR contracts that have expenses recorded in the last 3 months out of all active EOR contracts"
  }

  dimension: pct_active_contracts_with_equity {
    type: number
    label: "% Active contracts with equity"
    group_label: "Feature: Equity"
    sql: ${TABLE}.pct_active_contracts_with_equity ;;
    value_format_name: percent_2
    description: "Ratio of active contracts that have equity granter or offered out of all active contracts."
  }

  dimension: pct_active_contracts_with_time_off {
    type: number
    label: "% Active contracts with time off"
    group_label: "Feature: Time Off"
    sql: ${TABLE}.pct_active_contracts_with_time_off ;;
    value_format_name: percent_2
    description: "Ratio of active contracts that have time off requests submitted out of all active contracts except IC."
  }

  dimension: pct_active_workers_with_custom_field_value {
    type: number
    label: "% Active workers with custom field value"
    group_label: "Feature: Custom Field"
    sql: ${TABLE}.pct_active_workers_with_custom_field_value ;;
    value_format_name: percent_2
    description: "Ratio of active workers with at least one custom field value applied out of all active workers."
  }

  dimension: pct_active_contracts_with_benefits {
    type: number
    label: "% Active contracts with benefits"
    group_label: "Feature: Benefits"
    sql: ${TABLE}.pct_active_contracts_with_benefits ;;
    value_format_name: percent_2
    description: "Ratio of active EOR employees enrolled to at least one benefit out of all active EOR workers."
  }

  dimension: pct_active_contracts_with_misclassification_assessment {
    type: number
    label: "% Active workers with misclassification assessment"
    group_label: "Feature: Misclassification Assessment"
    sql: ${TABLE}.pct_active_contracts_with_misclassification_assessment ;;
    value_format_name: percent_2
    description: "Ratio of active IC workers with misclassification assessment of all active IC workers."
  }

#INTEGRATION POINTS
  dimension: points_integration_ats {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_ats ;;
    description: "1 point per Org if ATS integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_bookkeeping {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_bookkeeping ;;
    description: "1 point per Org if BOOKKEEPING integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_calendar {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_calendar ;;
    description: "1 point per Org if CALENDAR integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_company_communications {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_company_communications ;;
    description: "1 point per Org if COMPANY COMMUNICATIONS integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_expense_management {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_expense_management ;;
    description: "1 point per Org if EXPENSE MANAGEMENT integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_hris {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_hris ;;
    description: "1 point per Org if HRIS integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_sso {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_sso ;;
    description: "1 point per Org if SSO integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_equity {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_equity ;;
    description: "1 point per Org if Equity integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_time_tracking {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_time_tracking ;;
    description: "1 point per Org if Time tracking integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_deel_engage {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_deel_engage ;;
    description: "1 point per Org if DEEL ENGAGE integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_api {
    type: number
    group_label: "Points - integrations"
    sql:  ${TABLE}.points_integration_api ;;
    description: "Points granted for CSM due to API integration adoption."
  }


  #FEATURE POINTS

  dimension: points_feature_autopay {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_autopay ;;
    description: "1 point per Org if AUTOPAY feature is adopted."
  }

  dimension: points_feature_workflows {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_workflows ;;
    description: "1 point per Org if WORKFLOWS feature is adopted."
  }

  dimension: points_feature_equipment {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_equipment ;;
    description: "1 point per Org if EQUIPMENT feature is adopted."
  }

  dimension: points_feature_documents {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_documents ;;
    description: "1 point per Org if DOCUMENTS feature is adopted."
  }

  dimension: points_feature_org_chart {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_org_chart ;;
    description: "1 point per Org if ORG CHART feature is adopted."
  }

  dimension: points_feature_expenses {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_expenses ;;
    description: "1 point per Org if EXPENSES feature is adopted."
  }

  dimension: points_feature_background_check {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_background_check ;;
    description: "1 point per Org if BACKGROUND CHECK feature is adopted."
  }

  dimension: points_feature_roles {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_roles ;;
    description: "1 point per Org if ROLES feature is adopted."
  }

  dimension: points_feature_travel_insurance {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_travel_insurance ;;
    description: "1 point per Org if TRAVEL INSURANCE feature is adopted."
  }

  dimension: points_feature_deel_hr {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_deel_hr ;;
    description: "1 point per Org if DEEL HR feature is adopted."
  }

  dimension: points_feature_equity {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_equity ;;
    description: "1 point per Org if EQUITY feature is adopted."
  }

  dimension: points_feature_time_off {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_time_off ;;
    description: "1 point per Org if TIME OFF feature is adopted."
  }

  dimension: points_feature_custom_field {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_custom_field ;;
    description: "1 point per Org if CUSTOM FIELD feature is adopted."
  }

  dimension: points_feature_benefits {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_benefits ;;
    description: "1 point per Org if BENEFITS feature is adopted."
  }

  dimension: points_feature_misclassification_assessment {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_misclassification_assessment ;;
    description: "1 point per Org if MISCLASSIFICATION ASSESSMENT feature is adopted."
  }

  dimension: points_feature_deel_ai {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_deel_ai ;;
    description: "1 point per Org if DEEL AI feature is adopted."
  }

  # ENGAGEMENT POINTS

  dimension: points_engagement_referral_made {
    type: number
    group_label: "Engagement: Referrals"
    sql:  ${TABLE}.points_engagement_referral_made ;;
    description: "1 point per Org if referral was made in the last 6 months."
  }

  dimension: points_engagement_referral_closed {
    type: number
    group_label: "Engagement: Referrals"
    sql:  ${TABLE}.points_engagement_referral_closed ;;
    description: "1 point per Org if referral was closed successfully in the last 6 months."
  }

  dimension: points_engagement_stakeholder_seniority_finance {
    type: number
    group_label: "Engagement: Stakeholder Seniority Level"
    sql:  ${TABLE}.points_engagement_stakeholder_seniority_finance ;;
    description: "Points granted for CSMs for finance client's stakeholder seniority level."
  }

  dimension: points_engagement_stakeholder_seniority_hr {
    type: number
    group_label: "Engagement: Stakeholder Seniority Level"
    sql:  ${TABLE}.points_engagement_stakeholder_seniority_hr ;;
    description: "Points granted for CSMs for HR client's stakeholder seniority level."
  }



  #PRODUCT POINTS

  dimension: points_product_eor {
    type: number
    group_label: "Points - products"
    sql:  ${TABLE}.points_product_eor ;;
    description: "1 point per Org if there is at least one active EOR contract."
  }

  dimension: points_product_gp {
    type: number
    group_label: "Points - products"
    sql:  ${TABLE}.points_product_gp ;;
    description: "1 point per Org if there is at least one active GP contract."
  }

  dimension: points_product_peo {
    type: number
    group_label: "Points - products"
    sql:  ${TABLE}.points_product_peo ;;
    description: "1 point per Org if there is at least one active PEO contract."
  }

  dimension: points_product_ic_shielded {
    type: number
    group_label: "Points - products"
    sql:  ${TABLE}.points_product_ic_shielded ;;
    description: "1 point per Org if there is at least one active IC shielded contract."
  }

  dimension: points_product_ic {
    type: number
    group_label: "Points - products"
    sql:  ${TABLE}.points_product_ic ;;
    description: "1 point per Org if there is at least one active IC contract (Premium, Fixed, Payg, Milestone)."
  }

  dimension: points_product_eor_with_mobility {
    type: number
    group_label: "Points - products"
    sql:  ${TABLE}.points_product_eor_with_mobility ;;
    description: "1 point per Org if there is at least one active EOR contract with mobility."
  }

  dimension: points_product_hourly_eor {
    type: number
    group_label: "Points - products"
    sql:  ${TABLE}.points_product_hourly_eor ;;
    description: "1 point per Org if there is at least one active EOR hourly contract."
  }

  dimension: points_product_org_entities {
    type: number
    group_label: "Points - products"
    sql:  ${TABLE}.points_product_org_entities ;;
    description: "1 point per Org if organization has at least 2 entities."
  }

  #TOTAL POINTS

  dimension: feature_points {
    type: number
    group_label: "Points - aggregated"
    sql: ${TABLE}.feature_points ;;
    description: "Part of CSM scoring system - 1 feature adopted = 1 point; sum of points from all tracked features"
  }

  dimension: product_points {
    type: number
    group_label: "Points - aggregated"
    sql: ${TABLE}.product_points ;;
    description: "Part of CSM scoring system - 1 product active = 1 point; sum of points from all tracked products"
  }

  dimension: integration_points {
    type: number
    group_label: "Points - aggregated"
    sql: ${TABLE}.integration_points ;;
    description: "Part of CSM scoring system - 1 active integration = 1 point; sum of points from all tracked integrations"
  }

  dimension: engagement_points {
    type: number
    group_label: "Points - aggregated"
    sql: ${TABLE}.engagement_points ;;
    description: "Part of CSM scoring system - 1 engagement item = 1 point; sum of points from all engagement items"
  }

  dimension: total_points {
    type: number
    group_label: "Points - aggregated"
    sql: ${TABLE}.total_points ;;
    description: "Part of CSM scoring system - sum of feature, product and integration points"
  }

  dimension: golden_threshold {
    type: number
    group_label: "Points - aggregated"
    sql: ${TABLE}.golden_threshold ;;
    description: "Number of points required to reach golden status."
  }

  dimension: is_org_chart_adopted {
    type: yesno
    label: "Is Org Chart adopted"
    group_label: "Feature: Org Chart"
    sql: ${TABLE}.is_org_chart_adopted ;;
    description: "Flag (T/F) indicating if org chart is adopted by organization. Adopted in this case mean >85% of workers with a direct manager assigned."
  }

  dimension: is_deel_hr_adopted {
    type: yesno
    label: "Is Deel HR adopted"
    group_label: "Feature: Deel HR"
    sql: ${TABLE}.is_deel_hr_adopted ;;
    description: "Flag (T/F) indicating if Deel HR is adopted by organization. Adopted in this case mean all their workforce added to Deel."
  }

  dimension: is_golden_organization {
    type: yesno
    sql: ${TABLE}.is_golden_organization ;;
    description: "Flag (T/F) indicating if an organization is Golden organization. Golden organization has at least 8/10/12 points collected for Scale/L2/L1 from features, products and integratios"
    html: {% if value == 'No' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'Yes' %}
          <b><p style="color: #FFD700; font-size:100%; text-align:center">🟡 {{ rendered_value }}</p></b>
          {% endif %}
          ;;
  }

  dimension: is_deel_engage_enabled {
    type: yesno
    label: "Is Deel Engage enabled"
    group_label: "Integrations"
    sql: ${TABLE}.is_deel_engage_enabled ;;
    description: "Has Deel Engage feature enabled?"
  }

  dimension: is_api_integration_adopted {
    type: yesno
    label: "Is API integration adopted"
    group_label: "Integrations"
    sql: ${TABLE}.is_api_integration_adopted ;;
    description: "Has API integration adopted?"
  }

  dimension: peo_autopayroll_usage_level {
    type: string
    group_label: "Feature: PEO Autopayroll"
    sql: ${TABLE}.peo_autopayroll_usage_level ;;
    description: "Feature enabled on organization level; no_adoption: not anabled; adopted: enabled."
    html: {% if value == 'no_adoption' %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'early_adoption' %}
          <p style="color: #a25503; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value == 'adopted' %}
          <p style="color: green; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% endif %}
          ;;
  }

  dimension: is_peo_autopayroll_adopted {
    type: yesno
    label: "Is PEO Autopayroll adopted"
    group_label: "Feature: PEO Autopayroll"
    sql: ${TABLE}.is_peo_autopayroll_adopted ;;
    description: "Flag (T/F) indicating if PEO Autopayroll is adopted by organization."
  }

  dimension: peo_autopayroll_threshold_definition {
    type: string
    group_label: "Feature: PEO Autopayroll"
    sql: ${TABLE}.peo_autopayroll_threshold_definition ;;
    description: "Definition of PEO Autopayroll adoption threshold. Useful for reading historical data and checking if it changed over time."
  }

  dimension: points_feature_peo_autopayroll {
    type: number
    group_label: "Points - features"
    sql:  ${TABLE}.points_feature_deel_ai ;;
    description: "1 point per Org if PEO Autopayroll feature is adopted."
  }

  dimension: is_org_ongoing_adopter_of_golden_status_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_golden_status_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_golden_status_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_golden_status_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_golden_status_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_golden_status_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_golden_status_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_golden_status_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_golden_status_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_golden_status_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_golden_status_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_golden_status_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_golden_status_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_golden_status_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_golden_status_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_golden_status_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_golden_status_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_golden_status_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_workflows_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_workflows_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_workflows_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_workflows_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_workflows_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_workflows_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_workflows_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_workflows_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_workflows_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_workflows_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_workflows_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_workflows_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_workflows_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_workflows_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_workflows_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_workflows_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_workflows_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_workflows_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_org_chart_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_org_chart_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_org_chart_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_org_chart_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_org_chart_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_org_chart_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_org_chart_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_org_chart_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_org_chart_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_org_chart_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_org_chart_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_org_chart_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_org_chart_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_org_chart_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_org_chart_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_org_chart_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_org_chart_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_org_chart_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_deel_hr_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_deel_hr_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_deel_hr_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_deel_hr_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_deel_hr_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_deel_hr_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_deel_hr_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_deel_hr_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_deel_hr_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_deel_hr_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_deel_hr_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_deel_hr_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_deel_hr_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_deel_hr_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_deel_hr_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_deel_hr_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_deel_hr_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_deel_hr_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_roles_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_roles_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_roles_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_roles_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_roles_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_roles_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_roles_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_roles_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_roles_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_roles_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_roles_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_roles_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_roles_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_roles_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_roles_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_roles_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_roles_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_roles_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_equipment_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_equipment_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_equipment_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_equipment_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_equipment_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_equipment_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_equipment_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_equipment_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_equipment_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_equipment_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_equipment_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_equipment_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_equipment_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_equipment_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_equipment_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_equipment_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_equipment_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_equipment_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_autopay_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_autopay_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_autopay_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_autopay_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_autopay_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_autopay_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_autopay_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_autopay_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_autopay_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_autopay_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_autopay_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_autopay_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_autopay_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_autopay_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_autopay_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_autopay_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_autopay_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_autopay_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_documents_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_documents_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_documents_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_documents_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_documents_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_documents_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_documents_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_documents_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_documents_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_documents_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_documents_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_documents_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_documents_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_documents_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_documents_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_documents_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_documents_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_documents_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_travel_insurance_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_travel_insurance_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_travel_insurance_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_travel_insurance_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_travel_insurance_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_travel_insurance_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_travel_insurance_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_travel_insurance_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_travel_insurance_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_travel_insurance_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_travel_insurance_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_travel_insurance_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_travel_insurance_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_travel_insurance_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_travel_insurance_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_travel_insurance_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_travel_insurance_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_travel_insurance_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_background_check_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_background_check_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_background_check_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_background_check_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_background_check_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_background_check_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_background_check_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_background_check_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_background_check_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_background_check_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_background_check_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_background_check_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_background_check_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_background_check_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_background_check_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_background_check_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_background_check_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_background_check_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_expenses_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_expenses_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_expenses_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_expenses_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_expenses_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_expenses_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_expenses_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_expenses_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_expenses_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_expenses_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_expenses_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_expenses_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_expenses_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_expenses_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_expenses_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_expenses_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_expenses_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_expenses_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_equity_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_equity_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_equity_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_equity_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_equity_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_equity_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_equity_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_equity_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_equity_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_equity_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_equity_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_equity_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_equity_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_equity_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_equity_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_equity_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_equity_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_equity_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_time_off_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_time_off_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_time_off_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_time_off_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_time_off_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_time_off_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_time_off_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_time_off_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_time_off_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_time_off_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_time_off_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_time_off_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_time_off_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_time_off_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_time_off_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_time_off_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_time_off_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_time_off_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_custom_field_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_custom_field_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_custom_field_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_custom_field_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_custom_field_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_custom_field_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_custom_field_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_custom_field_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_custom_field_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_custom_field_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_custom_field_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_custom_field_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_custom_field_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_custom_field_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_custom_field_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_custom_field_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_custom_field_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_custom_field_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_benefits_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_benefits_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_benefits_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_benefits_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_benefits_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_benefits_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_benefits_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_benefits_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_benefits_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_benefits_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_benefits_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_benefits_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_benefits_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_benefits_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_benefits_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_benefits_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_benefits_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_benefits_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_misclassification_assessment_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_misclassification_assessment_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_misclassification_assessment_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_misclassification_assessment_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_misclassification_assessment_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_misclassification_assessment_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_misclassification_assessment_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_misclassification_assessment_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_misclassification_assessment_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_misclassification_assessment_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_misclassification_assessment_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_misclassification_assessment_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_misclassification_assessment_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_misclassification_assessment_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_misclassification_assessment_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_misclassification_assessment_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_misclassification_assessment_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_misclassification_assessment_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_referral_closed_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_referral_closed_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_engagement_referral_closed_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_referral_closed_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_engagement_referral_closed_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_referral_closed_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_referral_closed_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_referral_closed_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_engagement_referral_closed_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_referral_closed_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_engagement_referral_closed_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_referral_closed_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_referral_closed_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_referral_closed_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_engagement_referral_closed_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_referral_closed_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_engagement_referral_closed_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_referral_closed_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_referral_made_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_referral_made_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_engagement_referral_made_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_referral_made_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_engagement_referral_made_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_referral_made_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_referral_made_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_referral_made_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_engagement_referral_made_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_referral_made_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_engagement_referral_made_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_referral_made_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_referral_made_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_referral_made_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_engagement_referral_made_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_referral_made_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_engagement_referral_made_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_referral_made_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_deel_ai_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_deel_ai_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_deel_ai_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_deel_ai_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_deel_ai_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_deel_ai_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_deel_ai_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_deel_ai_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_deel_ai_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_deel_ai_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_deel_ai_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_deel_ai_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_deel_ai_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_deel_ai_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_deel_ai_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_deel_ai_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_deel_ai_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_deel_ai_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_product_gp_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_gp_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_product_gp_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_gp_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_product_gp_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_gp_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_product_gp_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_gp_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_product_gp_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_gp_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_product_gp_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_gp_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_product_gp_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_gp_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_product_gp_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_gp_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_product_gp_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_gp_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_product_eor_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_eor_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_product_eor_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_eor_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_product_eor_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_eor_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_product_eor_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_eor_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_product_eor_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_eor_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_product_eor_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_eor_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_product_eor_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_eor_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_product_eor_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_eor_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_product_eor_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_eor_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_product_peo_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_peo_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_product_peo_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_peo_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_product_peo_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_peo_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_product_peo_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_peo_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_product_peo_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_peo_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_product_peo_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_peo_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_product_peo_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_peo_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_product_peo_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_peo_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_product_peo_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_peo_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_product_ic_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_ic_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_product_ic_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_ic_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_product_ic_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_ic_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_product_ic_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_ic_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_product_ic_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_ic_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_product_ic_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_ic_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_product_ic_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_ic_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_product_ic_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_ic_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_product_ic_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_ic_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_product_ic_shielded_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_ic_shielded_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_product_ic_shielded_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_ic_shielded_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_product_ic_shielded_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_ic_shielded_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_product_ic_shielded_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_ic_shielded_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_product_ic_shielded_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_ic_shielded_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_product_ic_shielded_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_ic_shielded_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_product_ic_shielded_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_ic_shielded_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_product_ic_shielded_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_ic_shielded_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_product_ic_shielded_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_ic_shielded_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_product_eor_with_mobility_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_eor_with_mobility_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_product_eor_with_mobility_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_eor_with_mobility_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_product_eor_with_mobility_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_eor_with_mobility_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_product_eor_with_mobility_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_eor_with_mobility_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_product_eor_with_mobility_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_eor_with_mobility_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_product_eor_with_mobility_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_eor_with_mobility_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_product_eor_with_mobility_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_eor_with_mobility_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_product_eor_with_mobility_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_eor_with_mobility_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_product_eor_with_mobility_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_eor_with_mobility_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_product_hourly_eor_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_hourly_eor_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_product_hourly_eor_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_hourly_eor_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_product_hourly_eor_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_hourly_eor_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_product_hourly_eor_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_hourly_eor_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_product_hourly_eor_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_hourly_eor_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_product_hourly_eor_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_hourly_eor_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_product_hourly_eor_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_hourly_eor_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_product_hourly_eor_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_hourly_eor_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_product_hourly_eor_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_hourly_eor_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_product_org_entities_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_org_entities_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_product_org_entities_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_org_entities_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_product_org_entities_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_org_entities_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_product_org_entities_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_org_entities_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_product_org_entities_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_org_entities_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_product_org_entities_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_org_entities_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_product_org_entities_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_product_org_entities_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_product_org_entities_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_product_org_entities_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_product_org_entities_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_product_org_entities_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_integration_ats_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_ats_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_ats_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_ats_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_ats_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_ats_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_ats_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_ats_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_ats_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_ats_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_ats_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_ats_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_ats_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_ats_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_ats_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_ats_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_ats_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_ats_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_integration_bookkeeping_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_bookkeeping_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_bookkeeping_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_bookkeeping_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_bookkeeping_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_bookkeeping_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_bookkeeping_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_bookkeeping_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_bookkeeping_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_bookkeeping_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_bookkeeping_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_bookkeeping_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_bookkeeping_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_bookkeeping_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_bookkeeping_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_bookkeeping_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_bookkeeping_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_bookkeeping_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_integration_calendar_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_calendar_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_calendar_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_calendar_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_calendar_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_calendar_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_calendar_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_calendar_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_calendar_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_calendar_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_calendar_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_calendar_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_calendar_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_calendar_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_calendar_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_calendar_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_calendar_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_calendar_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_integration_company_communications_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_company_communications_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_company_communications_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_company_communications_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_company_communications_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_company_communications_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_company_communications_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_company_communications_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_company_communications_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_company_communications_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_company_communications_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_company_communications_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_company_communications_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_company_communications_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_company_communications_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_company_communications_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_company_communications_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_company_communications_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_integration_expense_management_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_expense_management_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_expense_management_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_expense_management_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_expense_management_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_expense_management_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_expense_management_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_expense_management_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_expense_management_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_expense_management_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_expense_management_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_expense_management_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_expense_management_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_expense_management_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_expense_management_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_expense_management_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_expense_management_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_expense_management_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_integration_hris_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_hris_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_hris_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_hris_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_hris_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_hris_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_hris_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_hris_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_hris_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_hris_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_hris_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_hris_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_hris_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_hris_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_hris_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_hris_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_hris_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_hris_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_integration_deel_engage_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_deel_engage_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_deel_engage_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_deel_engage_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_deel_engage_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_deel_engage_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_deel_engage_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_deel_engage_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_deel_engage_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_deel_engage_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_deel_engage_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_deel_engage_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_deel_engage_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_deel_engage_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_deel_engage_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_deel_engage_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_deel_engage_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_deel_engage_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_integration_sso_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_sso_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_sso_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_sso_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_sso_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_sso_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_sso_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_sso_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_sso_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_sso_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_sso_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_sso_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_sso_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_sso_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_sso_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_sso_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_sso_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_sso_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  # Equity

  dimension: is_org_ongoing_adopter_of_integration_equity_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_equity_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_equity_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_equity_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_equity_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_equity_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_equity_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_equity_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_equity_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_equity_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_equity_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_equity_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_equity_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_equity_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_equity_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_equity_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_equity_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_equity_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  # time Tracking

  dimension: is_org_ongoing_adopter_of_integration_time_tracking_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_time_tracking_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_time_tracking_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_time_tracking_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_time_tracking_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_time_tracking_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_time_tracking_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_time_tracking_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_time_tracking_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_time_tracking_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_time_tracking_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_time_tracking_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_time_tracking_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_time_tracking_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_time_tracking_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_time_tracking_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_time_tracking_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_time_tracking_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_integration_api_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_api_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_integration_api_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_api_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_integration_api_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_api_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_integration_api_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_api_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_integration_api_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_api_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_integration_api_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_api_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_integration_api_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_integration_api_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_integration_api_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_integration_api_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_integration_api_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_api_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_engagement_stakeholder_seniority_finance_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_stakeholder_seniority_finance_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_engagement_stakeholder_seniority_finance_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_stakeholder_seniority_finance_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_engagement_stakeholder_seniority_finance_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_stakeholder_seniority_finance_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_engagement_stakeholder_seniority_hr_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_stakeholder_seniority_hr_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_engagement_stakeholder_seniority_hr_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_stakeholder_seniority_hr_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_engagement_stakeholder_seniority_hr_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_engagement_stakeholder_seniority_hr_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_integration_api_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }

  dimension: is_org_ongoing_adopter_of_feature_peo_autopayroll_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_peo_autopayroll_day ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date as well as the day before."
  }

  dimension: is_org_new_adopter_of_feature_peo_autopayroll_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_peo_autopayroll_day ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a daily basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the day before."
  }

  dimension: is_org_churned_adopter_of_feature_peo_autopayroll_day {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_peo_autopayroll_day ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a daily basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the day before."
  }

  dimension: is_org_ongoing_adopter_of_feature_peo_autopayroll_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_peo_autopayroll_week ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date as well as the week before."
  }

  dimension: is_org_new_adopter_of_feature_peo_autopayroll_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_peo_autopayroll_week ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a weekly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the week before."
  }

  dimension: is_org_churned_adopter_of_feature_peo_autopayroll_week {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_peo_autopayroll_week ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a weekly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the week before."
  }

  dimension: is_org_ongoing_adopter_of_feature_peo_autopayroll_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_ongoing_adopter_of_feature_peo_autopayroll_month ;;
    description: "Flag (T/F) indicating if an organization is an ongoing adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date as well as the month before."
  }

  dimension: is_org_new_adopter_of_feature_peo_autopayroll_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_new_adopter_of_feature_peo_autopayroll_month ;;
    description: "Flag (T/F) indicating if an organization is a new adopter on a monthly basis, which means that a feature/integration/product was adopted on a certain date, but wasn't the month before."
  }

  dimension: is_org_churned_adopter_of_feature_peo_autopayroll_month {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_org_churned_adopter_of_feature_peo_autopayroll_month ;;
    description: "Flag (T/F) indicating if an organization is a churned adopter on a monthly basis, which means that a feature/integration/product wasn't adopted on a certain date, but was the month before."
  }
#}
}
