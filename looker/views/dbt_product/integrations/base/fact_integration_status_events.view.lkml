view: fact_integration_status_events {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_integrations.fact_integration_status_events
   -- if prod -- analytics.dbt_deel_integrations.fact_integration_status_events
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:07/31/24;;
## Updated date:07/31/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    type: string
    sql: ${TABLE}.pk ;;
    primary_key: yes
    hidden: yes
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: event_id {
    type: string
    sql: ${TABLE}.event_id ;;
    description: "The unique ID for the integration event. The event can be related to integration sync or plugin, currently only for syncs."
  }

  dimension: integration_id {
    type: string
    sql: ${TABLE}.integration_id ;;
    description: "UUID of the integration."
  }

  dimension: old_integration_id {
    type: string
    sql: ${TABLE}.old_integration_id ;;
    description: "Old number ID of the integration."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: integration_name {
    type: string
    sql: ${TABLE}.integration_name ;;
    description: "The name of the integration. e.g. `slack`, `bamboohr`, `xero` etc."
  }

  dimension: integration_category {
    type: string
    sql: ${TABLE}.integration_category ;;
    description: "The category of the integration e.g. `ats`, `accounting`, `calendar`, `expense management`, `hris` etc."
  }

  dimension: integration_status {
    type: string
    sql: ${TABLE}.integration_status ;;
    description: "Status of the integration.
    Can be one of `setting_up`, `ready`, `auth_required`, `auth_restored`, `auth_deleted`."
  }

  dimension: event_rank {
    type: number
    sql: ${TABLE}.event_rank ;;
    description: "The order of the event for an integration."
  }

  dimension: is_last_status {
    type: yesno
    sql: ${TABLE}.is_last_status ;;
    description: "Indicates if this is the latest status."
  }

  dimension: is_auth_required_now {
    type: yesno
    sql: ${TABLE}.is_auth_required_now ;;
    description: "Indicates if the current status is `auth_required`."
  }

  dimension: time_auth_required_to_restored_in_sec {
    type: number
    sql: ${TABLE}.time_auth_required_to_restored_in_sec ;;
    description: "Time in seconds from `auth_required` to `auth_restored`."
  }

  dimension: time_auth_required_to_deleted_in_sec {
    type: number
    sql: ${TABLE}.time_auth_required_to_deleted_in_sec ;;
    description: "Time in seconds from `auth_required` to `auth_deleted`."
  }

  dimension: time_still_in_auth_required_in_min {
    type: number
    sql: ${TABLE}.time_still_in_auth_required_in_min ;;
    description: "Time in minutes that the status has been `auth_required`."
  }

  dimension_group: event_created_at {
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
    sql: ${TABLE}.event_created_at ;;
    description: "The timestamp when the row was created."
  }

#}

}
