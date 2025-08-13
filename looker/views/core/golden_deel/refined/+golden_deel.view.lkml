include: "../base/golden_deel.view.lkml"
view: +golden_deel {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/20/23;;
## Updated date:12/13/23;;
## Description: This refined view for model that aims to track usage / adoption of all Deel features per organization.


##################
#---PARAMETERS---#
##################

#{


#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      organization_id,
      legal_company_name_clean,
      csm,
      organizations.csm_email,
      is_deel_hr_adopted,
      is_golden_organization,
      total_points,
      product_points,
      integration_points,
      feature_points,
      bundle_points,
      engagement_points
    ]
  }

  set: org_feature_usage_level_details {
    fields: [
      organization_id,
      legal_company_name_clean,
      csm,
      is_golden_organization,

      autopay_usage_level,
      count_clients_payment_autopay,
      workflows_usage_level,
      total_active_workflows_per_org,
      equipment_usage_level,
      pct_active_contracts_with_equipment,
      documents_usage_level,
      pct_active_profiles_with_documents,
      org_chart_usage_level,
      is_org_chart_adopted,
      background_check_usage_level,
      has_background_check_adopted,
      expenses_usage_level,
      pct_active_contracts_with_expenses,
      deel_hr_usage_level,
      is_deel_hr_adopted,
      roles_usage_level,
      pct_profiles_w_non_admin_roles_assigned,
      travel_insurance_usage_level,
      pct_active_contracts_with_travel_insurance,
      equity_usage_level,
      pct_active_contracts_with_equity,
      time_off_usage_level,
      pct_active_contracts_with_time_off,
      custom_field_usage_level,
      pct_active_workers_with_custom_field_value,
      benefits_usage_level,
      pct_active_contracts_with_benefits,
      active_contracts_with_benefits,
      misclassification_assessment_usage_level,
      pct_active_profiles_with_misclassification_assessment,
      deel_ai_usage_level,
      deel_ai_conversations_last_30_days,
      stakeholder_seniority_level_finance_usage_level,
      stakeholder_seniority_level_hr_usage_level,
      peo_autopayroll_usage_level,
      eor_equity_service_usage_level,
      pct_active_hris_profiles_eor_equity_enabled,
      client_payment_prefunding_usage_level,
      pct_orgs_w_prefunded_balance,
      client_payment_automated_billing_usage_level,
      deel_advance_usage_level,
      pct_ic_profiles_w_ongoing_approved_advance,
      eor_cost_calculator_usage_level,
      is_org_an_eor_cost_calculator_user,
      deel_hr_custom_reports_usage_level,
      count_custom_reports_30d,
      gp_expenses_usage_level,
      pct_active_gp_contracts_w_expenses,
      deel_advocate_usage_level,
      is_org_deel_advocate,
      deel_it_usage_level,
      is_deel_it_enabled
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count organizations"
  }

  measure: count_organizations_churned {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_organization_churned: "Yes"]
    drill_fields: [detail*]
    description: "Count organizations churned"
  }

  measure: count_organizations_not_churned {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_organization_churned: "No"]
    drill_fields: [detail*]
    description: "Count organizations not churned"
  }

  measure: count_golden_organizations {
    type: count_distinct
    sql: iff(${is_golden_organization} = 'Yes', ${organization_id}, null) ;;
    drill_fields: [detail*]
    description: "Count golden organizations."
  }

  measure: count_deel_hr_organizations {
    type: count_distinct
    sql: iff(${is_deel_hr_adopted} = 'Yes', ${organization_id}, null) ;;
    drill_fields: [detail*]
    description: "Count Deel HR organizations."
  }

  measure: count_deel_it_organizations {
    type: count_distinct
    sql: iff(${organizations.is_deel_it_enabled} = 'Yes', ${organization_id}, null) ;;
    drill_fields: [detail*]
    description: "Count Deel IT organizations."
  }

  measure: count_organizations_l1 {
    type: count_distinct
    sql:
      case
        when ${account_csm_segment} ilike '%L1%' then ${organization_id}
        else null
      end;;
    description: "Count organizations with a L1 type CSM segment"
  }

  measure: count_organizations_l2 {
    type: count_distinct
    sql:
      case
        when ${account_csm_segment} ilike '%L2%' then ${organization_id}
        else null
      end;;
    description: "Count organizations with a L2 type CSM segment"
  }

  measure: count_organizations_l3 {
    type: count_distinct
    sql:
      case
        when ${account_csm_segment} ilike '%L3%' then ${organization_id}
        else null
      end;;
    description: "Count organizations with a L3 type CSM segment"
  }

  measure: pct_golden_organizations {
    type: number
    label: "% Golden Organizations"
    sql: ${count_golden_organizations} / nullif(${count_organizations}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of organizations with golden badge."
    html: {% if value < 0.7 %}
    <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
    {% elsif value >= 0.7 %}
    <b><p style="color: #FFD700; font-size:100%; text-align:center">🟡 {{ rendered_value }}</p></b>
    {% endif %}
    ;;
  }

  measure: pct_deel_hr_organizations {
    type: number
    label: "% Deel HR Organizations"
    sql: ${count_deel_hr_organizations} / nullif(${count_organizations}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of organizations with Deel HR."
  }

  measure: pct_deel_it_organizations {
    type: number
    label: "% Deel IT Organizations"
    sql: ${count_deel_it_organizations} / nullif(${count_organizations}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of organizations with Deel IT."
  }

  measure: org_drill_down_details {
    type: count_distinct
    label: "Drill down details"
    sql: ${organization_id} ;;
    drill_fields: [org_feature_usage_level_details*]
    description: "Count organizations"
    html: {% if value > 0 %}
          <b><p style="color: #a3a3a3; font-size:100%; text-align:center">Details: {{ rendered_value }} ⤵️️</p></b>
          {% endif %} ;;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
