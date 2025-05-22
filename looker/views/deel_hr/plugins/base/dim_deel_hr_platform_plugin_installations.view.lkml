

view: dim_deel_hr_platform_plugin_installations {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.dim_deel_hr_platform_plugin_installations
   -- if prod -- analytics.deel_hr.dim_deel_hr_platform_plugin_installations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:05/21/25;;
## Updated date:05/21/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "A surrogate key generated using the organization ID and app name."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The Deel organization ID associated with the integration."
  }

  dimension: app_status {
    type: string
    sql: ${TABLE}.app_status ;;
    description: "The status of the organization app (e.g., active, inactive)."
  }

  dimension: integration_status {
    type: string
    sql: ${TABLE}.integration_status ;;
    description: "The status of the integration (e.g., active, inactive)."
  }

  dimension: app_name {
    type: string
    sql: ${TABLE}.app_name ;;
    description: "The name of the app in the plugins platform."
  }

  dimension: app_namespace {
    type: string
    sql: ${TABLE}.app_namespace ;;
    description: "The namespace of the app in the plugins platform."
  }

  dimension: integration_type {
    type: string
    sql: ${TABLE}.integration_type ;;
    description: "The type of integration (e.g., Slack, Zoom)."
  }

  dimension: is_installed {
    type: yesno
    sql: ${TABLE}.is_installed ;;
    description: "The app is installed if the integration type is Slack and the Status is Ready."
  }

  dimension: is_enabled {
    type: yesno
    sql: ${TABLE}.is_enabled ;;
    description: "The app is available to the Organization if Platform Plugins are enabled in admin."
  }

  dimension_group: integration_created_at {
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
    sql: ${TABLE}.integration_created_at ;;
    description: "The timestamp when the integration was created."
  }

  dimension_group: integration_updated_at {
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
    sql: ${TABLE}.integration_updated_at ;;
    description: "The timestamp when the integration was last updated."
  }

  dimension_group: integration_activated_at {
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
    sql: ${TABLE}.integration_activated_at ;;
    description: "The timestamp when the integration was activated."
  }

  dimension_group: organization_app_created_at {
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
    sql: ${TABLE}.organization_app_created_at ;;
    description: "The timestamp when the organization app was created in the plugins platform."
  }

  dimension_group: organization_app_updated_at {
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
    sql: ${TABLE}.organization_app_updated_at ;;
    description: "The timestamp when the organization app was last updated."
  }

#}

  measure: count {
    type: count
    drill_fields: [app_name]
  }
}
