view: metrics_deelhr__bu_product_org_daily {
  sql_table_name:
   -- if dev -- dev_analytics.core.metrics_deelhr__bu_product_org_daily
   -- if prod -- analytics.core.metrics_deelhr__bu_product_org_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:06/25/24;;
## Updated date:07/25/25;;
## Description:'Daily model for Deel HR metrics at organization level';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Serves as the primary key for the table, uniquely identifying each record."
  }

  dimension_group: reporting {
    description: "Date of the Deel HR activity"
    type: time
    sql: ${TABLE}.reporting_date ;;
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
  }
  dimension_group: earliest_time_off_approved {
    description: "Date of the first Time Off approved"
    type: time
    sql: ${TABLE}.earliest_time_off_approved_date ;;
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: ""
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: ""
  }

  dimension: count_custom_data_reports {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_custom_data_reports ;;
    description: ""
  }

  dimension: custom_fields {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_custom_fields_used ;;
    description: ""
  }

  dimension: dashboards {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_dashboards ;;
    description: ""
  }

  dimension: direct_employees {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_direct_employees ;;
    description: ""
  }

  dimension: direct_employees_logged_in {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_direct_employees_logged_in ;;
    description: ""
  }

  dimension: direct_employees_offboarded {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_direct_employees_offboarded ;;
    description: ""
  }

  dimension: direct_employees_onboarded {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_direct_employees_onboarded ;;
    description: ""
  }

  dimension: lightweight_profiles {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_lightweight_profiles ;;
    description: ""
  }

  dimension: lightweight_profiles_offboarded {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_lightweight_profiles_offboarded ;;
    description: ""
  }

  dimension: lightweight_profiles_onboarded {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_lightweight_profiles_onboarded ;;
    description: ""
  }

  dimension: mass_edits {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_mass_edits ;;
    description: ""
  }

  dimension: number_of_workers_mass_edited {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_number_of_workers_mass_edited ;;
    description: ""
  }

  dimension: org_chart {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_org_chart ;;
    description: ""
  }

  dimension: time_offs {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_time_offs ;;
    description: ""
  }

  dimension: workflows_used {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_workflows_used ;;
    description: ""
  }

  dimension: is_custom_data_reports_used_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_custom_data_reports_used_on_date ;;
    description: ""
  }

  dimension: is_custom_fields_used_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_custom_fields_used_on_date ;;
    description: ""
  }

  dimension: is_dashboards_used_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_dashboards_used_on_date ;;
    description: ""
  }

  dimension: is_deel_hr_auto_enabled {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_deel_hr_auto_enabled ;;
    description: ""
  }

  dimension: is_deel_hr_enabled {
    type: string
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_deel_hr_enabled ;;
    description: ""
  }

  dimension: is_mass_edits_used_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_mass_edits_used_on_date ;;
    description: ""
  }

  dimension: is_org_chart_used_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_org_chart_used_on_date ;;
    description: ""
  }

  dimension: is_time_offs_used_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_time_offs_used_on_date ;;
    description: ""
  }

  dimension: is_workflow_used_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_workflow_used_on_date ;;
    description: ""
  }

  dimension: is_deel_hr_active_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_deel_hr_active_on_date ;;
    description: ""
  }

  dimension: are_direct_employees_logged_in_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.are_direct_employees_logged_in_on_date ;;
    description: ""
  }

  dimension: are_direct_employees_offboarded_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.are_direct_employees_offboarded_on_date ;;
    description: ""
  }

  dimension: are_direct_employees_onboarded_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.are_direct_employees_onboarded_on_date ;;
    description: ""
  }

  dimension: are_lightweight_profiles_offboarded_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.are_lightweight_profiles_offboarded_on_date ;;
    description: ""
  }

  dimension: are_lightweight_profiles_onboarded_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.are_lightweight_profiles_onboarded_on_date ;;
    description: ""
  }

  dimension: is_custom_role_assigned_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_custom_role_assigned_on_date ;;
    description: ""
  }

  dimension: is_organization_active_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_organization_active_on_date ;;
    description: "Flag to indicate if an organization is considered active on reporting date."
  }

  dimension: has_active_approval_policy_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_active_approval_policy_on_date ;;
    description: ""
  }

  dimension: has_sub_feature_adoption_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_sub_feature_adoption_on_date ;;
    description: ""
  }

  dimension: has_policy_engagement_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_policy_engagement_on_date ;;
    description: ""
  }

  dimension: has_substitute_approver_configured_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_substitute_approver_configured_on_date ;;
    description: ""
  }

  dimension: count_relationships_assigned {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_relationships_assigned ;;
    description: "How many relationships were assigned to workers"
  }

  dimension: count_teams_created {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_teams_created ;;
    description: "How many different teams the org has created"
  }

  dimension: count_workers_with_assigned_relationships_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_workers_with_assigned_relationships_to_date ;;
    description: "This metric counts the number of active workers with any worker relationship assigned to date for a given organization"
  }

  dimension: count_workers_with_assigned_manager_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_workers_with_assigned_manager_to_date ;;
    description: "This metric counts the number of active workers with a manager assigned to date for a given organization"
  }

  dimension: count_workers_with_assigned_other_relationships_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_workers_with_assigned_other_relationships_to_date ;;
    description: "This metric counts the number of active workers with a relationship other than manager assigned to date for a given organization"
  }

  dimension: count_workers_with_assigned_structures_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_workers_with_assigned_structures_to_date ;;
    description: "This metric counts the number of active workers with an org structure assigned to date for a given organization"
  }

  dimension: has_majority_worker_relationships {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_majority_worker_relationships ;;
    description: "Boolean for are the majority of the orgs workers assigned a relationship"
  }

  dimension: has_majority_org_structure_assigned {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_majority_org_structure_assigned ;;
    description: "This metric tracks whether the number of workers assigned to an org structure over time meets or exceeds 50% of the active worker count within an organization"
  }

  dimension: has_reached_org_structure_setup {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_reached_org_structure_setup ;;
    description: "This metric tracks whether the organization has at least 1 org structure with a value, a worker assigned to an org structure and a worker assigned to a relationship"
  }

  dimension: has_time_off_sync_last_90d {
    type: yesno
    sql: ${TABLE}.has_time_off_sync_last_90d ;;
    group_label: "Deel HR Dimensions"
    description: "Boolean to mark whether the org has had a time off integration sync in the past 90 days"
  }

  dimension: eor_active_workers {
    type: number
    group_label: "Workforce and Active Workers"
    sql: ${TABLE}.eor_active_workers ;;
    description: "# Active workers - eor"
  }

  dimension: gp_active_workers {
    type: number
    group_label: "Workforce and Active Workers"
    sql: ${TABLE}.gp_active_workers;;
    description: "# Active workers - gp"
  }

  dimension: ic_active_workers {
    type: number
    group_label: "Workforce and Active Workers"
    sql: ${TABLE}.ic_active_workers ;;
    description: "# Active workers - ic"
  }

  dimension: hris_active_workers {
    type: number
    group_label: "Workforce and Active Workers"
    sql: ${TABLE}.hris_active_workers;;
    description: "# Active workers - hris"
  }

  dimension: peo_active_workers {
    type: number
    group_label: "Workforce and Active Workers"
    sql: ${TABLE}.peo_active_workers ;;
    description: "# Active workers - peo"
  }

  dimension: time_off_recipients_last_6_months_eor {
    type: number
    sql: ${TABLE}.count_recipients_last_6_months_eor ;;
    group_label: "Deel HR Dimensions"
    description: "How many active eor workers in the org have at least 1 time off request in previous 6 months"
  }

  dimension: time_off_recipients_last_6_months_gp {
    type: number
    sql: ${TABLE}.count_recipients_last_6_months_gp ;;
    group_label: "Deel HR Dimensions"
    description: "How many active gp workers in the org have at least 1 time off request in previous 6 months"
  }

  dimension: time_off_recipients_last_6_months_ic {
    type: number
    sql: ${TABLE}.count_recipients_last_6_months_ic ;;
    group_label: "Deel HR Dimensions"
    description: "How many active ic workers in the org have at least 1 time off request in previous 6 months"
  }

  dimension: time_off_recipients_last_6_months_hris {
    type: number
    sql: ${TABLE}.count_recipients_last_6_months_hris ;;
    group_label: "Deel HR Dimensions"
    description: "How many active hris workers in the org have at least 1 time off request in previous 6 months"
  }

  dimension: time_off_recipients_last_6_months_peo {
    type: number
    sql: ${TABLE}.count_recipients_last_6_months_peo ;;
    group_label: "Deel HR Dimensions"
    description: "How many active peo workers in the org have at least 1 time off request in previous 6 months"
  }

  dimension: count_demographic_fields_enabled_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_demographic_fields_enabled_to_date ;;
    description: "How many different demographic fields has the org enabled up to date"
  }

  dimension: count_demographic_fields_disabled_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_demographic_fields_disabled_to_date ;;
    description: "How many different demographic fields has the org manually disabled up to date"
  }

  dimension: count_demographic_fields_filled_on_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_demographic_fields_filled_on_date ;;
    description: "How many different demographic fields has the org enabled on said date"
  }

  dimension: count_demographic_fields_filled_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_demographic_fields_filled_to_date ;;
    description: "Count of demographic fields filled up to date"
  }

  dimension: count_workers_eligible_for_demographic_fields {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_workers_eligible_for_demographic_fields ;;
    description: "Count of workers that were eligible to fill the fields on said date for that org. Workers counted once per demographic field"
  }

  dimension: count_gender_fields_filled_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_gender_fields_filled_to_date ;;
    description: "Count of gender fields filled up to date"
  }

  dimension: count_workers_eligible_for_gender_field {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_workers_eligible_for_gender_field ;;
    description: "Count of workers that were eligible to fill the gender field on said date for that org"
  }

  dimension: count_ethnicity_fields_filled_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_ethnicity_fields_filled_to_date ;;
    description: "Count of ethnicity fields filled up to date"
  }

  dimension: count_workers_eligible_for_ethnicity_field {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_workers_eligible_for_ethnicity_field ;;
    description: "Count of workers that were eligible to fill the ethnicity field on said date for that org"
  }

  dimension: count_time_off_policies_created_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_time_off_policies_created_to_date ;;
    description: "Cumulative count of Time Off policies"
  }

  dimension: count_time_off_policies_assigned_to_date {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.count_time_off_policies_assigned_to_date ;;
    description: "Cumulative count of Time Off policies that are assigned to any worker"
  }

  dimension: count_active_workers {
    type: number
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.count_active_workers ;;
    description: "# Active workers - total"
  }

  dimension: is_org_chart_enabled {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_org_chart_enabled ;;
    description: "Whether the Org Chart is enabled for the organization"
  }

  dimension: is_org_chart_disabled_for_any_worker_type {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_org_chart_disabled_for_any_worker_type ;;
    description: "Whether the Org Chart visualization is disabled for any of the organization's worker types"
  }

  dimension: has_workforce_planning_enabled_on_date {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_workforce_planning_enabled_on_date ;;
    description: "True if workforce planning was enabled on the reporting date for that organization."
  }

  dimension: has_created_first_job_request {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_created_first_job_request ;;
    description: "True if the organization has created at least one job request."
  }

  dimension: has_created_first_job_position {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_created_first_job_position ;;
    description: "True if the organization has created at least one job position."
  }

  dimension: has_created_first_job_profile {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_created_first_job_profile ;;
    description: "True if the organization has created at least one job profile."
  }

  dimension: has_setup_moment_on_date {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.has_setup_moment_on_date ;;
    description: "The organization has Setup moment achieved on the reporting date"
  }

  dimension: has_aha_moment_on_date {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.has_aha_moment_on_date ;;
    description: "The organization has Aha moment achieved on the reporting date"
  }

  dimension: has_habit_moment_on_date {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.has_habit_moment_on_date ;;
    description: "The organization has Habit moment achieved on the reporting date"
  }

  dimension: has_workforce_data {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.has_workforce_data ;;
    description: "The organization has total workforce data on the reporting date"
  }

  dimension: is_deel_plugins_enabled {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.is_deel_plugins_enabled ;;
    description: "The organization has Plugins enabled on the reporting date"
  }

  dimension: is_meeting_habit_conditions {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.is_meeting_habit_conditions ;;
    description: "Whether the organization meets all the required qualifications for Habit moment on the said date."
  }

  dimension: is_percentage_workers_on_deel_above_threshold {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.is_percentage_workers_on_deel_above_threshold ;;
    description: "The organization has more than 80% of total workforce on Deel"
  }

  dimension: time_tracking_shift_entries {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.time_tracking_shift_entries ;;
    description: "The total number of distinct shift entries created via the time tracking API."
  }

  dimension: time_tracking_api_base_url {
    type: string
    hidden: yes
    sql: ${TABLE}.time_tracking_api_base_url ;;
    description: "The base URL of the API endpoint used for time tracking requests."
  }

  dimension: time_tracking_api_requests {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.time_tracking_api_requests ;;
    description: "The total number of API requests made by the organization to the time tracking endpoint."
  }

  dimension: time_tracking_failed_api_requests {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.time_tracking_failed_api_requests ;;
    description: "The total number of failed API requests made by the organization to the time tracking endpoint."
  }

  dimension: has_gp_or_hris_active_workers {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.has_gp_or_hris_active_workers ;;
    description: "This flag indicates whether the organization has active workers associated with either GP (Global Payroll) or HRIS (Human Resource Information System) integrations on the given date. t is derived from the orgs_with_gp_hris CTE, which checks if the count of distinct hris_profile_id is greater than 0."
  }

  dimension: has_used_hris_integration_l90d {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.has_used_hris_integration_l90d ;;
    description: "This flag indicates whether the organization has successfully used an HRIS integration in the last 90 days. It is derived from the orgs_with_active_hris_integrations CTE, which checks for successful HRIS syncs within the specified time frame. The flag is set to true if the organization has at least one successful sync; otherwise, it is false."
  }

  dimension: is_matching_setup_conditions {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.is_matching_setup_conditions ;;
    description: "This flag indicates whether the organization meets the setup conditions on a given date. The setup conditions are as follows:
      1. The percentage of active workers on Deel is greater than or equal to 80% of the total workforce.
      2. The organization has active workers associated with GP or HRIS integrations.
      3. The organization has not used an HRIS integration in the last 90 days."
  }

  dimension: is_num_habit_features_used_above_threshold {
    type: yesno
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.is_num_habit_features_used_above_threshold ;;
    description: "Whether the organization has used/adopted enough Habit features in last 30 days to qualify for Habit moment."
  }

  dimension: workforce_source {
    type: string
    group_label: "Workforce and Active Workers"
    sql: ${TABLE}.workforce_source ;;
    description: "The source of the total workforce information (e.g. cognism, user inputed data)"
  }

  dimension: percentage_workers_on_deel {
    type: string
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.percentage_workers_on_deel ;;
    description: "Active_count / total_workforce"
  }

  dimension: has_workforce_decreased {
    type: yesno
    group_label: "Workforce and Active Workers"
    sql: ${TABLE}.has_workforce_decreased ;;
    description: "Whether the org workforce has decreased compared to previous date"
  }

  dimension: have_active_workers_increased {
    type: yesno
    group_label: "Workforce and Active Workers"
    sql: ${TABLE}.have_active_workers_increased ;;
    description: "Whether the org's active workers on deel have increased compared to previous date"
  }

  dimension: n_days_from_deel_hr_first_snapshot {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.n_days_from_deel_hr_first_snapshot ;;
    description: "Number of days from the first snapshot (first date in which Deel HR was enabled)"
  }

  dimension: n_days_from_first_workforce_data {
    type: number
    group_label: "Workforce and Active Workers"
    sql: ${TABLE}.n_days_from_first_workforce_data ;;
    description: "Number of days from the first date in which total workforce is present"
  }

  dimension: setup_reached_reason {
    type: string
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.setup_reached_reason ;;
    description: "The cause of the Setup moment achievement"
  }

  dimension: workforce_source_on_setup_date {
    type: string
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.workforce_source_on_setup_date ;;
    description: "Workforce source on the date the company reached Setup moment"
  }

  dimension: habit_organization_engagement_decrease_reason {
    type: string
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.habit_organization_engagement_decrease_reason ;;
    description: "The primary reason attributed to the decrease in engagement, such as reduced feature usage."
  }

  dimension: habit_organization_engagement_status {
    type: string
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.habit_organization_engagement_status ;;
    description: "The engagement status with the Deel HR platform. Only valid for organizations that have reached Habit moment."
  }

  dimension: sum_habit_features_adopted_30d {
    type: number
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.sum_habit_features_adopted_30d ;;
    description: "Total count of habit features used by an organization over the previous 30 days."
  }
  dimension: active_count {
    type: number
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.active_count ;;
    description: "Active workers on Deel."
  }

  dimension: total_workforce {
    type: number
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.total_workforce ;;
    description: "Organization total workforce, output of the enrichment engine."
  }

  dimension: number_days_since_engagement_decrease {
    type: number
    group_label: "Deel HR Activation Funnel"
    sql: ${TABLE}.number_days_since_engagement_decrease ;;
    description: "The number of days that have passed since the organization's engagement status with the Deel HR platform has decreased. Only valid for organizations that have reached Habit moment and whose engagement have since then decreased."
  }

  dimension: perc_workers_assigned_manager {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.perc_workers_assigned_manager ;;
    description: "Percentage of active worker that have a manager assigned"
  }

  dimension: perc_workers_assigned_org_structure {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.perc_workers_assigned_org_structure ;;
    description: "Percentage of active worker that have a non-manager relation assigned"
  }

  dimension: perc_workers_assigned_other_relationships {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.perc_workers_assigned_other_relationships ;;
    description: "Percentage of active worker that have an org structure assigned"
  }

  dimension: perc_workers_assigned_relationships {
    type: number
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.perc_workers_assigned_relationships ;;
    description: "Percentage of active worker that have a worker relation assigned"
  }


  dimension: has_created_first_workflow {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_created_first_workflow ;;
    description: "Whether the organization has created its first workflow."
  }

  dimension: has_executed_first_global_workflow {
    type: yesno
    group_label: "Deel HR Dimensions"
    sql: ${TABLE}.has_executed_first_global_workflow ;;
    description: "Whether any global workflow has ever been executed for the organization."
  }
#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: count_custom_role_assignments {
    type: sum
    group_label: "Deel HR Measures"
    sql: ${TABLE}.count_custom_role_assignments  ;;
    description: "count of custom role assignments"
  }

#}

}
