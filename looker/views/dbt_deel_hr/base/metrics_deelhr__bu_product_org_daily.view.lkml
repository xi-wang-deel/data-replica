view: metrics_deelhr__bu_product_org_daily {
  sql_table_name:
   -- if dev -- dev_analytics.core.metrics_deelhr__bu_product_org_daily
   -- if prod -- analytics.core.metrics_deelhr__bu_product_org_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/25/24;;
## Updated date:06/25/24;;
## Description:'';;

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
    sql: ${TABLE}.count_custom_data_reports ;;
    description: ""
  }

  dimension: custom_fields {
    type: number
    sql: ${TABLE}.count_custom_fields ;;
    description: ""
  }

  dimension: dashboards {
    type: number
    sql: ${TABLE}.count_dashboards ;;
    description: ""
  }

  dimension: direct_employees {
    type: number
    sql: ${TABLE}.count_direct_employees ;;
    description: ""
  }

  dimension: direct_employees_logged_in {
    type: number
    sql: ${TABLE}.count_direct_employees_logged_in ;;
    description: ""
  }

  dimension: direct_employees_offboarded {
    type: number
    sql: ${TABLE}.count_direct_employees_offboarded ;;
    description: ""
  }

  dimension: direct_employees_onboarded {
    type: number
    sql: ${TABLE}.count_direct_employees_onboarded ;;
    description: ""
  }

  dimension: mass_edits {
    type: number
    sql: ${TABLE}.count_mass_edits ;;
    description: ""
  }

  dimension: number_of_workers_mass_edited {
    type: number
    sql: ${TABLE}.count_number_of_workers_mass_edited ;;
    description: ""
  }

  dimension: org_chart {
    type: number
    sql: ${TABLE}.count_org_chart ;;
    description: ""
  }

  dimension: time_offs {
    type: number
    sql: ${TABLE}.count_time_offs ;;
    description: ""
  }

  dimension: workflows_used {
    type: number
    sql: ${TABLE}.count_workflows_used ;;
    description: ""
  }

  dimension: is_custom_data_reports_used_on_date {
    type: yesno
    sql: ${TABLE}.is_custom_data_reports_used_on_date ;;
    description: ""
  }

  dimension: is_custom_fields_used_on_date {
    type: yesno
    sql: ${TABLE}.is_custom_fields_used_on_date ;;
    description: ""
  }

  dimension: is_dashboards_used_on_date {
    type: yesno
    sql: ${TABLE}.is_dashboards_used_on_date ;;
    description: ""
  }

  dimension: is_deel_hr_auto_enabled {
    type: yesno
    sql: ${TABLE}.is_deel_hr_auto_enabled ;;
    description: ""
  }

  dimension: is_deel_hr_enabled {
    type: string
    sql: ${TABLE}.is_deel_hr_enabled ;;
    description: ""
  }

  dimension: is_mass_edits_used_on_date {
    type: yesno
    sql: ${TABLE}.is_mass_edits_used_on_date ;;
    description: ""
  }

  dimension: is_org_chart_used_on_date {
    type: yesno
    sql: ${TABLE}.is_org_chart_used_on_date ;;
    description: ""
  }

  dimension: is_time_offs_used_on_date {
    type: yesno
    sql: ${TABLE}.is_time_offs_used_on_date ;;
    description: ""
  }

  dimension: is_workflow_used_on_date {
    type: yesno
    sql: ${TABLE}.is_workflow_used_on_date ;;
    description: ""
  }

  dimension: is_deel_hr_active_on_date {
    type: yesno
    sql: ${TABLE}.is_deel_hr_active_on_date ;;
    description: ""
  }

  dimension: are_direct_employees_logged_in_on_date {
    type: yesno
    sql: ${TABLE}.are_direct_employees_logged_in_on_date ;;
    description: ""
  }

  dimension: are_direct_employees_offboarded_on_date {
    type: yesno
    sql: ${TABLE}.are_direct_employees_offboarded_on_date ;;
    description: ""
  }

  dimension: are_direct_employees_onboarded_on_date {
    type: yesno
    sql: ${TABLE}.are_direct_employees_onboarded_on_date ;;
    description: ""
  }

  dimension: is_custom_role_assigned_on_date {
    type: yesno
    sql: ${TABLE}.is_custom_role_assigned_on_date ;;
    description: ""
  }

  dimension: is_organization_active_on_date {
    type: yesno
    sql: ${TABLE}.is_organization_active_on_date ;;
    description: "Flag to indicate if an organization is considered active on reporting date."
  }

  dimension: has_active_approval_policy_on_date {
    type: yesno
    sql: ${TABLE}.has_active_approval_policy_on_date ;;
    description: ""
  }

  dimension: has_sub_feature_adoption_on_date {
    type: yesno
    sql: ${TABLE}.has_sub_feature_adoption_on_date ;;
    description: ""
  }

  dimension: has_policy_engagement_on_date {
    type: yesno
    sql: ${TABLE}.has_policy_engagement_on_date ;;
    description: ""
  }

  dimension: has_substitute_approver_configured_on_date {
    type: yesno
    sql: ${TABLE}.has_substitute_approver_configured_on_date ;;
    description: ""
  }

  dimension: count_relationships_assigned {
    type: number
    sql: ${TABLE}.count_relationships_assigned ;;
    description: "How many relationships were assigned to workers"
  }

  dimension: count_teams_created {
    type: number
    sql: ${TABLE}.count_teams_created ;;
    description: "How many different teams the org has created"
  }

  dimension: has_org_structure_or_worker_relations_adopted {
    type: yesno
    sql: ${TABLE}.has_org_structure_or_worker_relations_adopted ;;
    description: "Boolean for has the organization adopted the Org Structure or Relations Features"
  }

  dimension: has_majority_worker_relationships {
    type: yesno
    sql: ${TABLE}.has_majority_worker_relationships ;;
    description: "Boolean for are the majority of the orgs workers assigned a relationship"
  }

  dimension: count_demographic_fields_enabled_to_date {
    type: number
    sql: ${TABLE}.count_demographic_fields_enabled_to_date ;;
    description: "How many different demographic fields has the org enabled up to date"
  }
  dimension: count_demographic_fields_disabled_to_date {
    type: number
    sql: ${TABLE}.count_demographic_fields_disabled_to_date ;;
    description: "How many different demographic fields has the org manually disabled up to date"
  }
  dimension: count_demographic_fields_filled_on_date {
    type: number
    sql: ${TABLE}.count_demographic_fields_filled_on_date ;;
    description: "How many different demographic fields has the org enabled on said date"
  }
  dimension: count_demographic_fields_filled_to_date {
    type: number
    sql: ${TABLE}.count_demographic_fields_filled_to_date ;;
    description: "How many different demographic fields has the org manually disabled on said date"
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
    sql: ${TABLE}.count_custom_role_assignments  ;;
    description: "count of custom role assignments"
  }

#}

}
