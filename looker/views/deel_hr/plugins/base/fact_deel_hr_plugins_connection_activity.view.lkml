view: fact_deel_hr_plugins_connection_activity {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_hr.fact_deel_hr_plugins_connection_activity
   -- if prod -- analytics.deel_hr.fact_deel_hr_plugins_connection_activity
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:06/06/25;;
## Updated date:06/06/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "A surrogate key generated to uniquely identify each record in the plugin connections table."
  }

  dimension_group: date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date ;;
    description: "The reference date."
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Indicates if it's the last day of the month or the current date."
  }

  dimension: plugin_installation_id {
    type: string
    sql: ${TABLE}.plugin_installation_id ;;
    description: "Unique key for each plugin installation for Deel Engage."
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "The current status of the plugin installation (e.g., ACTIVE, INACTIVE)."
  }

  dimension: plugin_id {
    type: string
    sql: ${TABLE}.plugin_id ;;
    description: "The unique identifier for the plugin associated with the installation."
  }

  dimension: app_name {
    type: string
    sql: ${TABLE}.app_name ;;
    description: "The name of the app associated with the plugin installation."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The unique identifier for the organization associated with the plugin installation."
  }

  dimension: is_app_active {
    type: yesno
    sql: ${TABLE}.is_app_active ;;
    description: "Indicates whether the app is currently active (true/false)."
  }

  dimension: billing_plugins_enabled {
    type: yesno
    sql: ${TABLE}.billing_plugins_enabled ;;
    description: "Indicates whether billing plugins are enabled for the organization (true/false)."
  }

  dimension_group: billing_status_changed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.billing_status_changed_at ;;
    description: "The timestamp when the billing status last changed."
  }

  dimension_group: billing_planned_stop_on_cycle_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.billing_planned_stop_on_cycle_at ;;
    description: "The planned stop date for the billing cycle."
  }

  dimension_group: billing_committed_until_cycle_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.billing_committed_until_cycle_at ;;
    description: "The date until which the billing is committed."
  }

  dimension_group: billing_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.billing_created_at ;;
    description: "The timestamp when the billing record was created."
  }

  dimension: is_slack_integration_installed {
    type: yesno
    sql: ${TABLE}.is_slack_integration_installed ;;
    description: "Indicates whether the Slack integration is installed (true/false)."
  }

  dimension: plugin_type {
    type: string
    sql: ${TABLE}.plugin_type ;;
    description: "Indicates whether the plugin is a legacy plugin or a platform plugin."
  }

  dimension: is_current_record {
    type: yesno
    sql: ${TABLE}.is_current_record ;;
    description: "Indicates whether the record is the most current version (true/false)."
  }

#}

  measure: count {
    type: count
    drill_fields: []
    description: "Count of plugin apps"
  }
}
