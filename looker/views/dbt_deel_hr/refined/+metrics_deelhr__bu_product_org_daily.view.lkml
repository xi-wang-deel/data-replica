include: "/looker/views/dbt_deel_hr/base/metrics_deelhr__bu_product_org_daily.view.lkml"

view: +metrics_deelhr__bu_product_org_daily {

###############################################
#----Deel HR MEASURES & Custom Dimensions ----#
###############################################

dimension: number_of_features_used {
  group_label: "Deel HR Dimensions"
  description: "How many features an organization used in the specified period"
  type: number
  sql:  (
          iff(${is_custom_data_reports_used_on_date} = 'yes',1,0)+
          iff(${is_custom_fields_used_on_date}='yes',1,0)+
          iff(${is_dashboards_used_on_date}='yes',1,0)+
          iff(${is_org_chart_used_on_date}='yes',1,0)+
          iff(${is_time_offs_used_on_date}='yes',1,0)+
          iff(${is_workflow_used_on_date}='yes',1,0)+
          iff(${is_mass_edits_used_on_date}='yes',1,0)+
          iff(${are_direct_employees_onboarded_on_date}='yes',1,0)+
          iff(${are_direct_employees_logged_in_on_date}='yes',1,0)+
          iff(${are_direct_employees_offboarded_on_date}='yes',1,0)
          ) ;;
}

dimension: has_any_demographic_fields_enabled {
  group_label: "Deel HR Dimensions"
  type: yesno
  sql: ${count_demographic_fields_enabled_to_date}>0 ;;
  description: "If the org enabled any demographic field"
}
dimension: has_any_demographic_fields_disabled {
  group_label: "Deel HR Dimensions"
  type: yesno
  sql: ${count_demographic_fields_disabled_to_date}>0 ;;
  description: "If the org manually disabled any demographic field"
}
dimension: has_disabled_all_demographic_fields {
  group_label: "Deel HR Dimensions"
  type: yesno
  sql: ${count_demographic_fields_enabled_to_date}=${count_demographic_fields_disabled_to_date} ;;
  description: "If the org manually disabled all the demographic field it had enabled"
}

dimension: count_active_workers_eor_gp {
  type: number
  sql: ${count_active_workers_eor}+${count_active_workers_gp};;
  description: "How many active gp workers the org has on date"
}

dimension: count_time_off_recipients_last_3_months_eor_gp {
  type: number
  sql: ${count_time_off_recipients_last_3_months_eor}+${count_time_off_recipients_last_3_months_gp} ;;
  group_label: "Deel HR Dimensions"
  description: "How many active gp workers in the org have at least 1 time off request in previous 3 months"
}

dimension: time_off_recipients_to_active_ratio_eor {
  type: number
  value_format_name: percent_2
  sql: LEAST(${count_time_off_recipients_last_3_months_eor}/NULLIF(${count_active_workers_eor},0),1) ;;
  group_label: "Deel HR Dimensions"
  description: "The ratio of eor requestors to active workers on a given date for a given org"
}

dimension: time_off_recipients_to_active_ratio_gp {
  type: number
  value_format_name: percent_2
  sql: LEAST(${count_time_off_recipients_last_3_months_gp}/NULLIF(${count_active_workers_gp},0),1) ;;
  group_label: "Deel HR Dimensions"
  description: "The ratio of gp requestors to active workers on a given date for a given org"
}

dimension: time_off_recipients_to_active_ratio_eor_gp {
  type: number
  value_format_name: percent_2
  sql: LEAST(${count_time_off_recipients_last_3_months_eor_gp}/NULLIF(${count_active_workers_eor_gp},0),1) ;;
  group_label: "Deel HR Dimensions"
  description: "The ratio of eor and gp requestors to active workers on a given date for a given org"
}

dimension: is_time_off_adopted_eor {
  type: yesno
  sql: ${time_off_recipients_to_active_ratio_eor}>0.2 ;;
  group_label: "Deel HR Dimensions"
  description: "True when eor time off recipients in last 3 months are at least 20% of active workers to date"
}

dimension: is_time_off_adopted_gp {
  type: yesno
  sql: ${time_off_recipients_to_active_ratio_gp}>0.2 ;;
  group_label: "Deel HR Dimensions"
  description: "True when gp time off recipients in last 3 months are at least 20% of active workers to date"
}

dimension: is_time_off_adopted_eor_gp {
  type: yesno
  sql: ${time_off_recipients_to_active_ratio_eor_gp}>0.2 ;;
  group_label: "Deel HR Dimensions"
  description: "True when eor and gp time off recipients in last 3 months are at least 20% of active workers to date"
}

measure: sum_direct_employees_onboarded {
  group_label: "Deel HR Measures"
  description: "The sum of the onboarded workers per date"
  type: sum
  sql: ${TABLE}.count_direct_employees_onboarded ;;
}

measure: sum_direct_employees {
  group_label: "Deel HR Measures"
  description: "The sum of the active workers per date"
  type: sum
  sql: ${TABLE}.count_direct_employees ;;
}

measure: sum_direct_employees_offboarded {
  group_label: "Deel HR Measures"
  description: "The sum of the offboarding workers per date"
  type: sum
  sql: ${TABLE}.count_direct_employees_offboarded ;;
}

measure: sum_direct_employees_logged_in {
  group_label: "Deel HR Measures"
  description: "Direct employees logged per date"
  type: sum
  sql: ${TABLE}.count_direct_employees_logged_in ;;
}

measure: sum_org_chart {
  group_label: "Deel HR Measures"
  description: "Count of Org chart feature used per date"
  type: sum
  sql: ${TABLE}.count_org_chart ;;
}

measure: sum_direct_employees_onboarded {
  group_label: "Deel HR Measures"
  description: "Count of Direct employees onboarded per date"
  type: sum
  sql: ${TABLE}.count_direct_employees_onboarded ;;
}

measure: sum_dashboards {
  group_label: "Deel HR Measures"
  description: "Count of Dashboards feature used per date"
  type: sum
  sql: ${TABLE}.count_dashboards ;;
}

measure: sum_custom_data_reports {
  group_label: "Deel HR Measures"
  description: "Count of Reports feature used per date"
  type: sum
  sql: ${TABLE}.count_custom_data_reports ;;
}

measure: sum_mass_edits {
  group_label: "Deel HR Measures"
  description: "Count of Mass edits feature used per date"
  type: sum
  sql: ${TABLE}.count_mass_edits ;;
}

measure: sum_time_offs {
  group_label: "Deel HR Measures"
  description: "Count of Time off feature used per date"
  type: sum
  sql: ${TABLE}.count_time_offs ;;
}

measure: sum_workflows {
  group_label: "Deel HR Measures"
  description: "Count of Workflows feature used per date"
  type: sum
  sql: ${TABLE}.count_workflows_used ;;
}

measure: count_custom_fields {
  group_label: "Deel HR Measures"
  description: "Count of Custom fields feature used per date"
  type: sum
  sql: ${TABLE}.count_custom_fields ;;
}

measure: count_organizations_used_custom_data_reports {
  group_label: "Deel HR Measures"
  description: "Count of Organizations that used Custom Data Reports on date"
  type: count_distinct
  sql: ${organization_id} ;;
  filters: [is_custom_data_reports_used_on_date: "Yes"]
}

measure: count_organizations_used_custom_fields {
  group_label: "Deel HR Measures"
  description: "Count of Organizations that used Custom Fields on date"
  type: count_distinct
  sql: ${organization_id} ;;
  filters: [is_custom_fields_used_on_date: "Yes"]
}

measure: count_organizations_used_dashboards {
  group_label: "Deel HR Measures"
  description: "Count of Organizations that used Analytics Dashboards on date"
  type: count_distinct
  sql: ${organization_id} ;;
  filters: [is_dashboards_used_on_date: "Yes"]
}

measure: count_organizations_used_mass_edit {
  group_label: "Deel HR Measures"
  description: "Count of Organizations that used Mass Edit on date"
  type: count_distinct
  sql: ${organization_id} ;;
  filters: [is_mass_edits_used_on_date: "Yes"]
}

measure: count_organizations_used_org_chart {
  group_label: "Deel HR Measures"
  description: "Count of Organizations that used Org Chart on date"
  type: count_distinct
  sql: ${organization_id} ;;
  filters: [is_org_chart_used_on_date: "Yes"]
}

measure: count_organizations_used_time_off {
  group_label: "Deel HR Measures"
  description: "Count of Organizations that used Time Off on date"
  type: count_distinct
  sql: ${organization_id} ;;
  filters: [is_time_offs_used_on_date: "Yes"]
}

measure: count_organizations_used_workflow {
  group_label: "Deel HR Measures"
  description: "Count of Organizations that used Workflow Automation on date"
  type: count_distinct
  sql: ${organization_id} ;;
  filters: [is_workflow_used_on_date: "Yes"]
}

measure: count_organizations_direct_employee_logged_in {
  group_label: "Deel HR Measures"
  description: "Count of Organizations where a Direct Employee logged in on date"
  type: count_distinct
  sql: ${organization_id} ;;
  filters: [are_direct_employees_logged_in_on_date: "Yes"]
}

  measure: count_organizations_relationships_structure_adopted {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that have more than 50% of their workforce assigned to a relationship"
    type: count_distinct
    sql: case when ${has_org_structure_or_worker_relations_adopted} then ${organization_id} end;;
  }

  measure: count_organizations_relationships_assigned {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that have more than 1 relationship created"
    type: count_distinct
    sql: case when ${count_relationships_assigned} > 1 then ${organization_id} end;;
  }

  measure: count_organizations_team_created {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that have at least 1 team created"
    type: count_distinct
    sql: case when ${count_teams_created} > 0 then ${organization_id} end;;
  }

  measure: count_organizations_majority_worker_relationships {
    group_label: "Deel HR Measures"
    description: "Count of Organizations that have the majority of workers with an assigned relationship"
    type: count_distinct
    sql: case when ${has_majority_worker_relationships} then ${organization_id} end;;
  }

  measure: average_number_worker_relationships {
    group_label: "Deel HR Measures"
    description: "Average number of relationships created"
    type: average
    sql: ${count_relationships_assigned};;
  }

  measure: total_number_worker_relationships {
    group_label: "Deel HR Measures"
    description: "Total number of relationships created"
    type: sum
    sql: ${count_relationships_assigned};;
  }

  measure: average_number_teams {
    group_label: "Deel HR Measures"
    description: "Average number of teams created"
    type: sum
    sql: ${count_teams_created};;
  }

  measure: total_number_teams {
    group_label: "Deel HR Measures"
    description: "Total number of teams created"
    type: sum
    sql: ${count_teams_created};;
  }

  measure: count_organizations_active {
    group_label: "General Measures"
    description: "Count of Organizations that were considered active (general active, not deel hr specific active) on date"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_organization_active_on_date: "Yes"]
  }

measure: count_organizations_feature_active_on_date {
  group_label: "Deel HR Measures"
  description: "Count of Organizations which had any of the Deel HR features used on a given date"
  type: count_distinct
  sql: ${organization_id} ;;
}

measure: count_organizations_time_off_adopted_eor_on_date {
  description: "Count of Organizations which had adopted Time Off for EOR workers on a given date"
  type: count_distinct
  sql: ${organization_id} ;;
  group_label: "Time Off Adption"
  filters: [is_time_off_adopted_eor: "Yes"]
}

measure: count_organizations_time_off_adopted_gp_on_date {
  description: "Count of Organizations which had adopted Time Off for GP workers on a given date"
  type: count_distinct
  sql: ${organization_id} ;;
  group_label: "Time Off Adption"
  filters: [is_time_off_adopted_gp: "Yes"]
  }

measure: count_organizations_time_off_adopted_eor_gp_on_date {
  description: "Count of Organizations which had adopted Time Off for EOR and GP workers on a given date"
  type: count_distinct
  sql: ${organization_id} ;;
  group_label: "Time Off Adption"
  filters: [is_time_off_adopted_eor_gp: "Yes"]
  }

measure: sum_active_workers_eor {
  group_label: "Deel HR Measures"
  description: "Number of active EOR workers on date"
  type: sum
  sql: ${count_active_workers_eor} ;;
}

measure: sum_active_workers_gp {
  group_label: "Deel HR Measures"
  description: "Number of active GP workers on date"
  type: sum
  sql: ${count_active_workers_gp} ;;
}

measure: sum_active_workers_eor_gp {
  group_label: "Deel HR Measures"
  description: "Number of active EOR/GP workers on date"
  type: sum
  sql: ${count_active_workers_eor_gp} ;;
}

measure: sum_time_off_recipients_last_3_months_eor {
  description: "Number of EOR workers with Time Off requests in the previous 3 months"
  type: sum
  sql: ${count_time_off_recipients_last_3_months_eor} ;;
  group_label: "Time Off Adption"
}

measure: sum_time_off_recipients_last_3_months_gp {
  description: "Number of GP workers with Time Off requests in the previous 3 months"
  type: sum
  sql: ${count_time_off_recipients_last_3_months_gp} ;;
  group_label: "Time Off Adption"
}

measure: sum_time_off_recipients_last_3_months_eor_gp {
  description: "Number of EOR/GP workers with Time Off requests in the previous 3 months"
  type: sum
  sql: ${count_time_off_recipients_last_3_months_eor_gp} ;;
  group_label: "Time Off Adption"
}

  measure: count_organizations_with_demographic_fields_enabled {
    group_label: "Deel HR Measures"
    description: "Count of Organizations which had enabled any demographic field"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_any_demographic_fields_enabled: "Yes"]
  }

  measure: count_organizations_with_demographic_fields_disabled {
    group_label: "Deel HR Measures"
    description: "Count of Organizations which had manually disabled any demographic field"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_any_demographic_fields_disabled: "Yes"]
}


}
