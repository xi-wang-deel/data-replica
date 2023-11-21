include: "/looker/views/dbt_product/base/golden_deel.view.lkml"
view: +golden_deel {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/20/23;;
## Updated date:10/23/23;;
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
      is_golden_organization,
      total_points,
      product_points,
      integration_points,
      feature_points
    ]
  }

  set: org_feature_usage_level_details {
    fields: [
      organization_id,
      legal_company_name_clean,
      csm,
      is_golden_organization,
      autopay_usage_level,
      pct_active_contracts_with_autopay,
      workflows_usage_level,
      total_active_workflows_per_org,
      equipment_usage_level,
      pct_active_contracts_with_equipment,
      documents_usage_level,
      pct_active_contracts_with_documents,
      org_chart_usage_level,
      is_org_chart_adopted,
      background_check_usage_level,
      active_contracts_with_background_check,
      expenses_usage_level,
      pct_active_contracts_with_expenses,
      deel_hr_usage_level,
      is_deel_hr_adopted,
      roles_usage_level,
      profiles_with_org_admin_role,
      profiles_with_team_admin_role,
      profiles_with_non_admin_role,
      travel_insurance_usage_level,
      pct_active_contracts_with_travel_insurance
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  #INTEGRATION POINTS
  dimension: points_integration_ats {
    type: number
    group_label: "Points - integrations"
    sql:  iff(${count_active_ats_integrations} > 0, 1, 0) ;;
    description: "1 point per Org if ATS integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_bookkeeping {
    type: number
    group_label: "Points - integrations"
    sql:  iff(${count_active_bookkeeping_integrations} > 0, 1, 0) ;;
    description: "1 point per Org if BOOKKEEPING integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_calendar {
    type: number
    group_label: "Points - integrations"
    sql:  iff(${count_active_calendar_integrations} > 0, 1, 0) ;;
    description: "1 point per Org if CALENDAR integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_company_communications {
    type: number
    group_label: "Points - integrations"
    sql:  iff(${count_active_company_communications_integrations} > 0, 1, 0) ;;
    description: "1 point per Org if COMPANY COMMUNICATIONS integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_expense_management {
    type: number
    group_label: "Points - integrations"
    sql:  iff(${count_active_expense_management_integrations} > 0, 1, 0) ;;
    description: "1 point per Org if EXPENSE MANAGEMENT integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_hris {
    type: number
    group_label: "Points - integrations"
    sql:  iff(${count_active_hris_integrations} > 0, 1, 0) ;;
    description: "1 point per Org if HRIS integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_sso {
    type: number
    group_label: "Points - integrations"
    sql:  iff(${count_active_sso_integrations} > 0, 1, 0) ;;
    description: "1 point per Org if SSO integration is active (no matter how many unique integrations)."
  }

  dimension: points_integration_deel_engage {
    type: number
    group_label: "Points - integrations"
    sql:  iff(${is_deel_engage_enabled} = 'Yes', 1, 0) ;;
    description: "1 point per Org if DEEL ENGAGE integration is active (no matter how many unique integrations)."
  }


  #FEATURE POINTS

  dimension: points_feature_autopay {
    type: number
    group_label: "Points - features"
    sql:  iff(${autopay_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if AUTOPAY feature is adopted."
  }

  dimension: points_feature_workflows {
    type: number
    group_label: "Points - features"
    sql:  iff(${workflows_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if WORKFLOWS feature is adopted."
  }

  dimension: points_feature_equipment {
    type: number
    group_label: "Points - features"
    sql:  iff(${equipment_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if EQUIPMENT feature is adopted."
  }

  dimension: points_feature_documents {
    type: number
    group_label: "Points - features"
    sql:  iff(${documents_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if DOCUMENTS feature is adopted."
  }

  dimension: points_feature_org_chart {
    type: number
    group_label: "Points - features"
    sql:  iff(${org_chart_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if ORG CHART feature is adopted."
  }

  dimension: points_feature_expenses {
    type: number
    group_label: "Points - features"
    sql:  iff(${expenses_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if EXPENSES feature is adopted."
  }

  dimension: points_feature_background_check {
    type: number
    group_label: "Points - features"
    sql:  iff(${background_check_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if BACKGROUND CHECK feature is adopted."
  }

  dimension: points_feature_roles {
    type: number
    group_label: "Points - features"
    sql:  iff(${roles_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if ROLES feature is adopted."
  }

  dimension: points_feature_travel_insurance {
    type: number
    group_label: "Points - features"
    sql:  iff(${travel_insurance_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if TRAVEL INSURANCE feature is adopted."
  }

  dimension: points_feature_deel_hr {
    type: number
    group_label: "Points - features"
    sql:  iff(${deel_hr_usage_level} = 'adopted', 1, 0) ;;
    description: "1 point per Org if DEEL HR feature is adopted."
  }


  #PRODUCT POINTS

  dimension: points_product_eor {
    type: number
    group_label: "Points - products"
    sql:  iff(${active_eor_contracts} > 0, 1, 0) ;;
    description: "1 point per Org if there is at least one active EOR contract."
  }

  dimension: points_product_gp {
    type: number
    group_label: "Points - products"
    sql:  iff(${active_gp_contracts} > 0, 1, 0) ;;
    description: "1 point per Org if there is at least one active GP contract."
  }

  dimension: points_product_peo {
    type: number
    group_label: "Points - products"
    sql:  iff(${active_peo_contracts} > 0, 1, 0) ;;
    description: "1 point per Org if there is at least one active PEO contract."
  }

  dimension: points_product_ic_milestone {
    type: number
    group_label: "Points - products"
    sql:  iff(${active_ic_milestone_contracts} > 0, 1, 0) ;;
    description: "1 point per Org if there is at least one active IC Milestone contract."
  }

  dimension: points_product_ic_fixed {
    type: number
    group_label: "Points - products"
    sql:  iff(${active_ic_fixed_contracts} > 0, 1, 0) ;;
    description: "1 point per Org if there is at least one active IC Fixed contract."
  }

  dimension: points_product_ic_payg {
    type: number
    group_label: "Points - products"
    sql:  iff(${active_ic_payg_contracts} > 0, 1, 0) ;;
    description: "1 point per Org if there is at least one active IC Payg contract."
  }

  dimension: points_product_ic_shielded {
    type: number
    group_label: "Points - products"
    sql:  iff(${active_ic_shielded_contracts} > 0, 1, 0) ;;
    description: "1 point per Org if there is at least one active IC shielded contract."
  }

  dimension: points_product_ic_premium {
    type: number
    group_label: "Points - products"
    sql:  iff(${active_contracts_with_premium} > 0, 1, 0) ;;
    description: "1 point per Org if there is at least one active IC Premium contract."
  }

  dimension: points_product_eor_with_mobility {
    type: number
    group_label: "Points - products"
    sql:  iff(${active_eor_contracts_with_mobility} > 0, 1, 0) ;;
    description: "1 point per Org if there is at least one active EOR contract with mobility."
  }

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

  measure: count_golden_organizations {
    type: count_distinct
    sql: iff(${is_golden_organization} = 'Yes', ${organization_id}, null) ;;
    drill_fields: [detail*]
    description: "Count golden organizations."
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
