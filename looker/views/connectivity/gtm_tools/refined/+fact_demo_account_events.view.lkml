include: "../base/fact_demo_account_events.view.lkml"

view: +fact_demo_account_events {

##################
#---VIEW ADMIN---#
##################

## Owner: Luiz Brito
## Created date: 2025-03-18
## Updated date: 2025-03-18
## Description: Metrics on demo account generation attempts


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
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
  measure: num_account_generation_started {
    type: count_distinct
    sql: ${demo_email};;
    description: "Unique demo accounts that started creation"
    value_format_name: decimal_0
  }

  measure: num_accounts_generated {
    type: count_distinct
    sql: CASE WHEN ${is_account_generated} THEN ${demo_email} END ;;
    description: "Unique demo accounts successfully created"
    value_format_name: decimal_0
  }

  measure: num_system_generated_accounts {
    type: count_distinct
    sql: CASE WHEN ${is_account_generated} AND ${account_type} = 'system-generated' THEN ${demo_email} END ;;
    description: "Unique system-generated demo accounts successfully created"
    value_format_name: decimal_0
  }

  measure: num_user_generated_accounts {
    type: count_distinct
    sql: CASE WHEN ${is_account_generated} AND ${account_type} = 'user-generated' THEN ${demo_email} END ;;
    description: "Unique user-generated demo accounts successfully created"
    value_format_name: decimal_0
  }

  measure: num_users_completed {
    type: count_distinct
    sql: CASE WHEN ${is_account_generated} THEN ${user_email} END ;;
    description: "Unique users who completed at least one account"
    value_format_name: decimal_0
  }

  measure: num_errors {
    type: sum
    sql: CASE WHEN ${is_error} THEN 1 END ;;
    description: "Total number of errors encountered"
    value_format_name: decimal_0
  }

  measure: avg_completion_time {
    type: average
    sql: ${account_creation_duration_in_minutes} ;;
    description: "Average time taken to create an account (in minutes)"
    value_format_name: decimal_1
  }

  measure: pct_is_deel_it_enabled{
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_deel_it_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_deel_it_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_vms_enabled{
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_vms_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_vms_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_analytics_enabled{
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_analytics_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_analytics_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_plugin_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_plugins_enabled} = 'yes' THEN ${demo_email} END)
    /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with plugin enabled"
    value_format_name: percent_2
  }

  measure: pct_is_deel_engage_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_deel_engage_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_deel_engage_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_compensation_management_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_compensation_management_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_compensation_management_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_global_payroll_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_global_payroll_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_global_payroll_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_payroll_connect_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_payroll_connect_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_payroll_connect_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_hris_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_hris_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_hris_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_peo_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_peo_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_peo_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_mobility_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_mobility_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_mobility_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_workflow_automation_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_workflow_automation_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_workflow_automation_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_prevent_account_deletion_enabled {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_prevent_account_deletion_enabled} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_prevent_account_deletion_enabled"
    value_format_name: percent_2
  }

  measure: pct_is_global_payroll_customized {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_global_payroll_customized} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_global_payroll_customized"
    value_format_name: percent_2
  }

  measure: pct_is_contractor_settings_customized {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_contractor_settings_customized} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_contractor_settings_customized"
    value_format_name: percent_2
  }

  measure: pct_is_eor_settings_customized {
    type: number
    sql: (COUNT(DISTINCT CASE WHEN ${is_eor_settings_customized} = 'yes' THEN ${demo_email} END)
      /NULLIF(COUNT(DISTINCT ${demo_email}), 0)) ;;
    description: "Percentage of demo accounts with is_eor_settings_customized"
    value_format_name: percent_2
  }
}
