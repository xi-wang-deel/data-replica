include: "../base/metrics_deelhr__bu_product_org_daily.view.lkml"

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

dimension: eor_gp_active_workers {
  type: number
  sql: ${eor_active_workers}+${gp_active_workers};;
  description: "How many active gp workers the org has on date"
}

dimension: time_off_recipients_last_6_months_eor_gp {
  type: number
  sql: ${time_off_recipients_last_6_months_eor}+${time_off_recipients_last_6_months_gp} ;;
  group_label: "Time Off"
  description: "How many active gp workers in the org have at least 1 time off request in previous 6 months"
}

dimension: time_off_recipients_to_active_ratio_eor {
  type: number
  value_format_name: percent_2
  sql: LEAST(${time_off_recipients_last_6_months_eor}/NULLIF(${eor_active_workers},0),1) ;;
  group_label: "Time Off"
  description: "The ratio of eor requestors to active workers on a given date for a given org"
}

dimension: time_off_recipients_to_active_ratio_gp {
  type: number
  value_format_name: percent_2
  sql: LEAST(${time_off_recipients_last_6_months_gp}/NULLIF(${gp_active_workers},0),1) ;;
  group_label: "Time Off"
  description: "The ratio of gp requestors to active workers on a given date for a given org"
}

dimension: time_off_recipients_to_active_ratio_ic {
  type: number
  value_format_name: percent_2
  sql: LEAST(${time_off_recipients_last_6_months_ic}/NULLIF(${ic_active_workers},0),1) ;;
  group_label: "Time Off"
  description: "The ratio of ic requestors to active workers on a given date for a given org"
}

dimension: time_off_recipients_to_active_ratio_hris {
  type: number
  value_format_name: percent_2
  sql: LEAST(${time_off_recipients_last_6_months_hris}/NULLIF(${hris_active_workers},0),1) ;;
  group_label: "Time Off"
  description: "The ratio of hris requestors to active workers on a given date for a given org"
}

dimension: time_off_recipients_to_active_ratio_peo {
  type: number
  value_format_name: percent_2
  sql: LEAST(${time_off_recipients_last_6_months_peo}/NULLIF(${peo_active_workers},0),1) ;;
  group_label: "Time Off"
  description: "The ratio of peo requestors to active workers on a given date for a given org"
}

dimension: time_off_recipients_to_active_ratio_eor_gp {
  type: number
  value_format_name: percent_2
  sql: LEAST(${time_off_recipients_last_6_months_eor_gp}/NULLIF(${eor_gp_active_workers},0),1) ;;
  group_label: "Time Off"
  description: "The ratio of eor and gp requestors to active workers on a given date for a given org"
}

dimension: is_time_off_adopted_eor {
  type: yesno
  sql: ${time_off_recipients_to_active_ratio_eor}>0.2 ;;
  group_label: "Time Off"
  description: "True when eor time off recipients in last 6 months are at least 20% of active workers to date"
}

dimension: is_time_off_adopted_gp {
  type: yesno
  sql: ${time_off_recipients_to_active_ratio_gp}>0.2 ;;
  group_label: "Time Off"
  description: "True when gp time off recipients in last 6 months are at least 20% of active workers to date"
}

dimension: is_time_off_adopted_eor_gp {
  type: yesno
  sql: ${time_off_recipients_to_active_ratio_eor_gp}>0.2 ;;
  group_label: "Time Off"
  description: "True when eor and gp time off recipients in last 6 months are at least 20% of active workers to date"
}

dimension: is_time_off_adopted_ic {
  type: yesno
  sql: ${time_off_recipients_to_active_ratio_ic}>0.2 ;;
  group_label: "Time Off"
  description: "True when ic time off recipients in last 6 months are at least 20% of active workers to date"
}

dimension: is_time_off_adopted_hris {
  type: yesno
  sql: ${time_off_recipients_to_active_ratio_hris}>0.2 ;;
  group_label: "Time Off"
  description: "True when hris time off recipients in last 6 months are at least 20% of active workers to date"
}

dimension: is_time_off_adopted_peo {
  type: yesno
  sql: ${time_off_recipients_to_active_ratio_peo}>0.2 ;;
  group_label: "Time Off"
  description: "True when peo time off recipients in last 6 months are at least 20% of active workers to date"
}

dimension: has_created_first_workflow_or_executed_global_workflow {
  type: yesno
  sql: iff(${has_created_first_workflow} = TRUE OR ${has_executed_first_global_workflow} = TRUE , true, false) ;;
  group_label: "Deel HR Dimensions"
  description: "Whether any local workflow has been created or any global workflow has ever been executed for the organization."
}

##### METRICS #####


measure: sum_direct_employees_onboarded {
  group_label: "Deel HR Measures"
  description: "The sum of the onboarded workers per date"
  type: sum
  sql: ${direct_employees_onboarded} ;;
}

measure: sum_direct_employees {
  group_label: "Deel HR Measures"
  description: "The sum of the active workers per date"
  type: sum
  sql: ${direct_employees} ;;
}

measure: sum_direct_employees_offboarded {
  group_label: "Deel HR Measures"
  description: "The sum of the offboarding workers per date"
  type: sum
  sql: ${direct_employees_offboarded} ;;
}

measure: sum_direct_employees_logged_in {
  group_label: "Deel HR Measures"
  description: "Direct employees logged per date"
  type: sum
  sql: ${direct_employees_logged_in} ;;
}

  measure: sum_lightweight_profiles_onboarded {
    group_label: "Deel HR Measures"
    description: "The sum of the onboarded lightweight profiles per date"
    type: sum
    sql: ${lightweight_profiles_onboarded} ;;
  }

  measure: sum_lightweight_profiles {
    group_label: "Deel HR Measures"
    description: "The sum of the active lightweight profiles per date"
    type: sum
    sql: ${lightweight_profiles} ;;
  }

  measure: sum_lightweight_profiles_offboarded {
    group_label: "Deel HR Measures"
    description: "The sum of the offboarding lightweight profiles per date"
    type: sum
    sql: ${lightweight_profiles_offboarded} ;;
  }

measure: sum_org_chart {
  group_label: "Deel HR Measures"
  description: "Count of Org chart feature used per date"
  type: sum
  sql: ${org_chart} ;;
}

measure: sum_direct_employees_onboarded {
  group_label: "Deel HR Measures"
  description: "Count of Direct employees onboarded per date"
  type: sum
  sql: ${direct_employees_onboarded} ;;
}

measure: sum_dashboards {
  group_label: "Deel HR Measures"
  description: "Count of Dashboards feature used per date"
  type: sum
  sql: ${dashboards} ;;
}

measure: sum_custom_data_reports {
  group_label: "Deel HR Measures"
  description: "Count of Reports feature used per date"
  type: sum
  sql: ${count_custom_data_reports} ;;
}

measure: sum_mass_edits {
  group_label: "Deel HR Measures"
  description: "Count of Mass edits feature used per date"
  type: sum
  sql: ${mass_edits} ;;
}

measure: sum_time_offs {
  group_label: "Time Off"
  description: "Count of Time off feature used per date"
  type: sum
  sql: ${time_offs} ;;
}

measure: sum_workflows {
  group_label: "Deel HR Measures"
  description: "Count of Workflows feature used per date"
  type: sum
  sql: ${workflows_used} ;;
}

measure: count_custom_fields {
  group_label: "Deel HR Measures"
  description: "Count of Custom fields feature used per date"
  type: sum
  sql: ${custom_fields} ;;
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
  group_label: "Time Off"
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
  group_label: "Time Off"
  filters: [is_time_off_adopted_eor: "Yes"]
}

measure: count_organizations_time_off_adopted_gp_on_date {
  description: "Count of Organizations which had adopted Time Off for GP workers on a given date"
  type: count_distinct
  sql: ${organization_id} ;;
  group_label: "Time Off"
  filters: [is_time_off_adopted_gp: "Yes"]
  }

measure: count_organizations_time_off_adopted_eor_gp_on_date {
  description: "Count of Organizations which had adopted Time Off for EOR and GP workers on a given date"
  type: count_distinct
  sql: ${organization_id} ;;
  group_label: "Time Off"
  filters: [is_time_off_adopted_eor_gp: "Yes"]
  }

measure: total_active_workers {
  group_label: "Deel HR Measures"
  description: "# Active workers - Total"
  type: sum
  sql: ${count_active_workers} ;;
}

measure: total_eor_active_workers {
  group_label: "Deel HR Measures"
  description: "# Active workers - EOR"
  type: sum
  sql: ${eor_active_workers} ;;
}

measure: total_gp_active_workers {
  group_label: "Deel HR Measures"
  description: "# Active workers - GP"
  type: sum
  sql: ${gp_active_workers} ;;
}

measure: total_eor_gp_active_workers {
  group_label: "Deel HR Measures"
  description: "# Active workers - EOR+GP"
  type: sum
  sql: ${eor_gp_active_workers} ;;
}

measure: total_ic_active_workers {
  group_label: "Deel HR Measures"
  description: "# Active workers - IC"
  type: sum
  sql: ${ic_active_workers} ;;
}

measure: total_hris_active_workers {
  group_label: "Deel HR Measures"
  description: "# Active workers - HRIS"
  type: sum
  sql: ${hris_active_workers} ;;
}

measure: total_peo_active_workers {
  group_label: "Deel HR Measures"
  description: "# Active workers - PEO"
  type: sum
  sql: ${peo_active_workers} ;;
}

measure: total_time_off_recipients_last_6_months_eor {
  description: "Number of EOR workers with Time Off requests in the previous 6 months"
  type: sum
  sql: ${time_off_recipients_last_6_months_eor} ;;
  group_label: "Time Off"
}

measure: total_time_off_recipients_last_6_months_gp {
  description: "Number of GP workers with Time Off requests in the previous 6 months"
  type: sum
  sql: ${time_off_recipients_last_6_months_gp} ;;
  group_label: "Time Off"
}

measure: total_time_off_recipients_last_6_months_eor_gp {
  description: "Number of EOR/GP workers with Time Off requests in the previous 6 months"
  type: sum
  sql: ${time_off_recipients_last_6_months_eor_gp} ;;
  group_label: "Time Off"
}

measure: total_time_off_recipients_last_6_months_ic {
  description: "Number of IC workers with Time Off requests in the previous 6 months"
  type: sum
  sql: ${time_off_recipients_last_6_months_ic} ;;
  group_label: "Time Off"
}

measure: total_time_off_recipients_last_6_months_hris {
  description: "Number of HRIS workers with Time Off requests in the previous 6 months"
  type: sum
  sql: ${time_off_recipients_last_6_months_hris} ;;
  group_label: "Time Off"
}

measure: total_time_off_recipients_last_6_months_peo {
  description: "Number of PEO workers with Time Off requests in the previous 6 months"
  type: sum
  sql: ${time_off_recipients_last_6_months_peo} ;;
  group_label: "Time Off"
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

  measure: sum_demographic_fields_filled_to_date {
    group_label: "Deel HR Measures"
    description: "Count of demographic fields filled up to date"
    type: sum
    sql: ${count_demographic_fields_filled_to_date} ;;
  }

  measure: sum_workers_eligible_for_demographic_fields {
    group_label: "Deel HR Measures"
    description: "Count of workers that were eligible to fill the fields on said date for that org. Workers counted once per demographic field"
    type: sum
    sql: ${count_workers_eligible_for_demographic_fields} ;;
  }

  measure: sum_gender_fields_filled_to_date {
    group_label: "Deel HR Measures"
    description: "Count of demographic gender fields filled up to date"
    type: sum
    sql: ${count_gender_fields_filled_to_date} ;;
  }

  measure: sum_workers_eligible_for_gender_field {
    group_label: "Deel HR Measures"
    description: "Count of workers that were eligible to fill the gender field on said date for that org"
    type: sum
    sql: ${count_workers_eligible_for_gender_field} ;;
  }

  measure: sum_ethnicity_fields_filled_to_date {
    group_label: "Deel HR Measures"
    description: "Count of demographic ethnicity fields filled up to date"
    type: sum
    sql: ${count_ethnicity_fields_filled_to_date} ;;
  }

  measure: sum_workers_eligible_for_ethnicity_field {
    group_label: "Deel HR Measures"
    description: "Count of workers that were eligible to fill the ethnicity field on said date for that org"
    type: sum
    sql: ${count_workers_eligible_for_ethnicity_field} ;;
  }

  measure: sum_time_off_policies_created_to_date {
    group_label: "Time Off"
    description: "Total Time Off policies created to date"
    type: sum
    sql: ${count_time_off_policies_created_to_date} ;;
  }

  measure: sum_time_off_policies_assigned_to_date {
    group_label: "Time Off"
    description: "Total Time Off policies created to date that are assigned to any worker"
    type: sum
    sql: ${count_time_off_policies_assigned_to_date} ;;
  }

  measure: sum_time_off_policies_created_to_date {
    group_label: "Time Off"
    description: "Count of Organizations with Time Off policies created to date"
    type: count_distinct
    sql: case when ${count_time_off_policies_created_to_date} > 0 then ${organization_id} end;;
  }

  measure: sum_time_off_policies_assigned_to_date {
    group_label: "Time Off"
    description: "Count of Organizations with Time Off policies assigned to any worker"
    type: count_distinct
    sql: case when ${count_time_off_policies_assigned_to_date} > 0 then ${organization_id} end;;
  }

  measure: organizations_with_setup_moment {
    group_label: "Activation Metrics"
    description: "Count of Organizations with Setup moment achieved on the reporting date"
    type: count_distinct
    sql: case when ${has_setup_moment_on_date} = 'yes' then ${organization_id} end;;
  }

  measure: organizations_with_aha_moment {
    group_label: "Activation Metrics"
    description: "Count of Organizations with Aha moment achieved on the reporting date"
    type: count_distinct
    sql: case when ${has_aha_moment_on_date} = 'yes' then ${organization_id} end;;
  }

  measure: organizations_with_Habit_moment {
    group_label: "Activation Metrics"
    description: "Count of Organizations with Habit moment achieved on the reporting date"
    type: count_distinct
    sql: case when ${has_habit_moment_on_date} = 'yes' then ${organization_id} end;;
  }

  measure: organizations_with_all_habit_moment_conditions_respected_to_date {
    group_label: "Activation Metrics"
    description: "Count of Organizations that would reach Habit moment on the reporting date because it meets all the requirements"
    type: count_distinct
    sql: case when ${is_meeting_habit_conditions} = 'yes' then ${organization_id} end;;
  }

  measure: organizations_with_80_percent_workforce_on_deel {
    group_label: "Activation Metrics"
    description: "Count of Organizations with more than 80% of workforce on Deel"
    type: count_distinct
    sql: case when ${is_percentage_workers_on_deel_above_threshold} = 'yes' then ${organization_id} end;;
  }

  measure: habit_organizations_engaged {
    group_label: "Activation Metrics"
    description: "Count of Habit Organizations still engaged with the Deel HRIS"
    type: count_distinct
    sql: case when ${habit_organization_engagement_status} = 'engaged' then ${organization_id} end;;
  }

    measure: habit_organizations_churned_from_hris {
    group_label: "Activation Metrics"
    description: "Count of Habit Organizations churned from the Deel HRIS"
    type: count_distinct
    sql: case when ${habit_organization_engagement_status} = 'churned_from_hris' then ${organization_id} end;;
  }

  measure: habit_organizations_inactive {
    group_label: "Activation Metrics"
    description: "Count of Habit Organizations inactive on the Deel HRIS"
    type: count_distinct
    sql: case when ${habit_organization_engagement_status} = 'inactive' then ${organization_id} end;;
  }

  measure: habit_organizations_disengaged {
    group_label: "Activation Metrics"
    description: "Count of Habit Organizations disengaged with the Deel HRIS"
    type: count_distinct
    sql: case when ${habit_organization_engagement_status} = 'disengaged' then ${organization_id} end;;
  }

  measure: habit_organizations_at_risk {
    group_label: "Activation Metrics"
    description: "Count of Habit Organizations at risk of disengaging from the Deel HRIS"
    type: count_distinct
    sql: case when ${habit_organization_engagement_status} = 'at_risk' then ${organization_id} end;;
  }

  measure: count_organizations_with_workforce_planning_enabled {
  group_label: "Deel HR Measures"
  description: "Count of Organizations that had Workforce Planning enabled on date"
  type: count_distinct
  sql: ${organization_id} ;;
  filters: [has_workforce_planning_enabled_on_date: "Yes"]
  }

}
