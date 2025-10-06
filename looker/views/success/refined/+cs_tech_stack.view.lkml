include: "../base/cs_tech_stack.view.lkml"

view: +cs_tech_stack {

##################
#---PARAMETERS---#
##################

#{

#}

##################
#------SETS------#
##################

#{

  set: detail_clients {
    fields: [
      organization_id,
      organization_name,
      is_active_in_month,
      is_escalations_only,
      is_included_in_portfolio,
      data_score,
      risk_score,
      tech_stack_score,
      hris_provider_final_clean,
      contractor_eor_provider_final_clean,
      global_payroll_provider_final_clean,
      domestic_payroll_provider_final_clean,
      applicant_tracking_provider_final_clean,
    ]
  }

  set: detail_clients_with_outdated_fields {
    fields: [
      organization_id,
      hris_provider_final_clean,
      is_last_hris_provider_update_more_than_6_months_old_or_missing,
      contractor_eor_provider_final_clean,
      is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing,
      global_payroll_provider_final_clean,
      is_last_global_payroll_provider_update_more_than_6_months_old_or_missing,
      domestic_payroll_provider_final_clean,
      is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing,
      applicant_tracking_provider_final_clean,
      is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing
    ]
  }

  set: detail_clients_with_full_tech_stack_known {
    fields: [
      organization_id,
      hris_provider_final_clean,
      contractor_eor_provider_final_clean,
      global_payroll_provider_final_clean,
      domestic_payroll_provider_final_clean,
      applicant_tracking_provider_final_clean,
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: day_after_reporting_date {
    label: "Day After Reporting Date"
    description: "Day after Reporting Date"
    sql: dateadd(day,1,${reporting_date}) ;;
    type: date
    hidden: yes
  }

  dimension: risk_level_final_vlooker {
    group_label: "Tech Stack Dimensions"
    label: "Risk Level Final"
    description: "Level of risk associated with the organization as a whole, corresponding to the highest risk level across the organization's tech stack."
    sql:
    case
      when ${risk_level_final} = 'no risk' then '0. no risk'
      when ${risk_level_final} = 'low risk' then '1. low risk'
      when ${risk_level_final} = 'medium risk' then '2. medium risk'
      when ${risk_level_final} = 'high risk' then '3. high risk'
    end
    ;;
    type: string
  }
#}

##################
#----MEASURES----#
##################

#{
  measure: total_active_clients {
    label: "# Active Clients"
    description: "Number of CS Active clients that have completed their onboarding. A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    sql: ${organization_id};;
    filters: [is_active_in_month: "yes"]
    type: count_distinct
    drill_fields: [detail_clients*]
    value_format_name: decimal_0
  }

  measure: total_clients_in_portfolio {
    label: "# Clients in Portfolio"
    description: "Number of CS Active clients that have completed their onboarding (and are not assigned to the 'Scaled Pooled' segment, if the reporting date is before '2025-01-01'). A CS Active Client is a client that has started generating SaaS Revenue and is not churned or churning in the reporting month."
    sql: ${organization_id};;
    filters: [is_included_in_portfolio : "yes"]
    type: count_distinct
    drill_fields: [detail_clients*]
    value_format_name: decimal_0
  }

  measure: total_clients_with_order_form {
    label: "# Clients w/ Order Form"
    description: "Number of CS Active clients that have an active order form in admin on the Reporting Timeframe."
    sql: ${organization_id};;
    filters: [is_active_in_month: "yes", has_order_form: "Yes"]
    type: count_distinct
    drill_fields: [detail_clients*]
    value_format_name: decimal_0
  }

  measure: perc_clients_with_order_form {
    label: "% Clients w/ Order Form"
    description: "Percentage of CS Active clients that have an active order form in admin on the Reporting Timeframe."
    sql: ${total_clients_with_order_form} / nullif(${total_active_clients}, 0) ;;
    type: number
    drill_fields: [detail_clients*]
    value_format_name: percent_0
  }

  measure: total_clients_with_high_risk_competitor {
    label: "# Clients w/ Major Competitor"
    description: "Number of clients that have at least 1 tech stack field with a high risk competitor"
    sql: ${organization_id};;
    filters: [is_active_in_month : "yes", has_high_risk_competitor: "yes"]
    type: count_distinct
    drill_fields: [detail_clients*]
    value_format_name: decimal_0
  }

  measure: total_clients_with_outdated_fields {
    label: "# Clients w/ Outdated Fields"
    description: "Number of clients that have at least 1 tech stack field that has been updated more than 6 months before the reporting date or is missing altogether."
    sql: ${organization_id};;
    filters: [is_active_in_month : "yes", has_any_field_more_than_6_months_old_or_missing: "yes"]
    type: count_distinct
    drill_fields: [detail_clients_with_outdated_fields*]
    value_format_name: decimal_0
  }

  measure: perc_clients_with_outdated_fields {
    label: "% Clients w/ Outdated Fields"
    description: "Percentage of clients that have at least 1 tech stack field that has been updated more than 6 months before the reporting date or is missing altogether."
    sql: ${total_clients_with_outdated_fields} / nullif(${total_active_clients}, 0);;
    type: number
    drill_fields: [detail_clients_with_outdated_fields*]
    value_format_name: percent_0
  }

  measure: total_clients_with_full_tech_stack_known {
    label: "# Clients w/ Full Tech Stack Known"
    description: "Number of clients that have had all their tech stack fields filled in."
    sql: ${organization_id};;
    filters: [is_active_in_month : "yes", data_score_: "= 5"]
    type: count_distinct
    drill_fields: [detail_clients_with_full_tech_stack_known*]
    value_format_name: decimal_0
  }

  measure: perc_clients_with_full_tech_stack_known {
    label: "% Clients w/ Full Tech Stack Known"
    description: "Percentage of clients that have had all their tech stack fields filled in."
    sql: ${total_clients_with_full_tech_stack_known} / nullif(${total_active_clients}, 0);;
    type: number
    drill_fields: [detail_clients_with_full_tech_stack_known*]
    value_format_name: percent_0
  }

  measure: total_clients_with_full_tech_stack_recently_updated {
    label: "# Clients w/ Full Tech Stack Recently Updated"
    description: "Number of clients that have had all their tech stack fields updated within the 6 months prior to the reporting date."
    sql: ${organization_id};;
    filters: [is_active_in_month : "yes", has_all_fields_less_than_6_months_old: "yes"]
    type: count_distinct
    drill_fields: [detail_clients*]
    value_format_name: decimal_0
  }

  measure: perc_clients_with_full_tech_stack_recently_updated {
    label: "% Clients w/ Full Tech Stack Recently Updated"
    description: "Percentage of clients that have had all their tech stack fields updated within the 6 months prior to the reporting date."
    sql: ${total_clients_with_full_tech_stack_recently_updated} / nullif(${total_active_clients}, 0);;
    type: number
    drill_fields: [detail_clients*]
    value_format_name: percent_0
  }

  measure: tech_stack_completion {
    label: "Tech Stack Completion"
    description: "Percentage of known tech stack."
    sql: ${tech_stack_completion_};;
    filters: [is_active_in_month : "yes"]
    type: average
    drill_fields: [detail_clients*]
    value_format_name: percent_0
  }

  measure: data_score {
    label: "Data Score"
    description: "Score for tech stack data availability and accuracy (1 point for each of the 5 tech stack fields, if correctly filled in)."
    sql: ${data_score_};;
    filters: [is_active_in_month : "yes"]
    type: average
    drill_fields: [detail_clients*]
    value_format_name: decimal_1
  }

  measure: risk_score {
    label: "Risk Score"
    description: "Score for (lack of) churn risk (1 point for each of the 4 tech stack fields (ATS field is not included in the Risk Score), if they are not one of the main competitors)."
    sql: ${risk_score_};;
    filters: [is_active_in_month : "yes"]
    type: average
    drill_fields: [detail_clients*]
    value_format_name: decimal_1
  }

  measure: consolidation_score {
    label: "Consolidation Score"
    description: "Score for the CSM's tech stack consolidation efforts. 1 point is attributed if there are no high risk competitors (consolidation is not critical) or if there are 1 or more products with a high risk competitor, with an existing opportunity to consolidate (even if the opportunity has already been closed). Otherwise, 0 points are attributed."
    sql: ${consolidation_score_};;
    filters: [is_active_in_month : "yes"]
    type: average
    drill_fields: [detail_clients*]
    value_format_name: decimal_1
  }

  measure: tech_stack_score {
    label: "Tech Stack Score"
    description: "Final tech stack score, consisting of the sum of the data_score, risk_score and consolidation_score."
    sql: ${tech_stack_score_};;
    filters: [is_active_in_month : "yes"]
    type: average
    drill_fields: [detail_clients*]
    value_format_name: decimal_1
  }
#}

}
