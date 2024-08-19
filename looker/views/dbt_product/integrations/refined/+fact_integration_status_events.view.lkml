include: "/looker/views/dbt_product/integrations/base/fact_integration_status_events.view.lkml"
view: +fact_integration_status_events {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-03-11
## Updated date: 2024-06-21



##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{

    set: detail {
      fields: [
      ]
    }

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

# # # # # # # # # # # # # # # GENERIC METRIC  # # # # # # # # # # # # # # #

  measure: count_organizations {
    type: count_distinct
    description: "count organizations"
    sql: ${organization_id} ;;
    drill_fields: [detail*]
  }

  measure: count_integrations {
    type: count_distinct
    description: "count integrations"
    sql: ${integration_id} ;;
    drill_fields: [detail*]
  }

  measure: count_event_id {
    type: count_distinct
    description: "count event id"
    sql: ${event_id} ;;
    drill_fields: [detail*]
  }

  measure: count_auth_deleted {
    type: count_distinct
    group_label: "Auth Count Metrics"
    filters: [integration_status: "auth_deleted"]
    description: "count auth deleted"
    sql: ${event_id} ;;
    drill_fields: [detail*]
  }

  measure: count_auth_restored {
    type: count_distinct
    group_label: "Auth Count Metrics"
    filters: [integration_status: "auth_restored"]
    description: "count auth restored"
    sql: ${event_id} ;;
    drill_fields: [detail*]
  }

  measure: count_auth_lost {
    type: count_distinct
    group_label: "Auth Count Metrics"
    filters: [integration_status: "auth_required"]
    description: "count auth lost"
    sql: ${event_id} ;;
    drill_fields: [detail*]
  }

  measure: avg_time_auth_required_to_restored_in_sec {
    type: average
    group_label: "Time Metrics"
    description: "Average Time in seconds from `auth_required` to `auth_restored`."
    value_format_name: decimal_1
    sql: ${time_auth_required_to_restored_in_sec} ;;
    drill_fields: [detail*]
  }

  measure: avg_time_auth_required_to_deleted_in_sec {
    type: average
    group_label: "Time Metrics"
    description: "Average Time in seconds from `auth_required` to `auth_deleted`."
    sql: ${time_auth_required_to_deleted_in_sec} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: avg_time_auth_required_to_restored_in_min {
    type: average
    group_label: "Time Metrics"
    description: "Average Time in mins from `auth_required` to `auth_restored`."
    value_format_name: decimal_1
    sql: ${time_auth_required_to_restored_in_sec}/60 ;;
    drill_fields: [detail*]
  }

  measure: avg_time_auth_required_to_deleted_in_min {
    type: average
    group_label: "Time Metrics"
    description: "Average Time in mins from `auth_required` to `auth_deleted`."
    sql: ${time_auth_required_to_deleted_in_sec}/60 ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: avg_time_still_in_auth_required_in_min {
    type: average
    group_label: "Time Metrics"
    description: "Average Time in minutes that the status has been `auth_required`."
    sql: ${time_still_in_auth_required_in_min} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
  }

  measure: median_time_auth_required_to_restored_in_sec {
    type: median
    group_label: "Time Metrics"
    description: "Median Time in seconds from `auth_required` to `auth_restored`."
    sql: ${time_auth_required_to_restored_in_sec} ;;
    drill_fields: [detail*]
  }

  measure: median_time_auth_required_to_deleted_in_sec {
    type: median
    group_label: "Time Metrics"
    description: "Median Time in seconds from `auth_required` to `auth_deleted`."
    sql: ${time_auth_required_to_deleted_in_sec} ;;
    drill_fields: [detail*]
  }

  measure: median_time_auth_required_to_restored_in_min {
    type: median
    group_label: "Time Metrics"
    description: "Median Time in mins from `auth_required` to `auth_restored`."
    sql: ${time_auth_required_to_restored_in_sec}/60 ;;
    drill_fields: [detail*]
  }

  measure: median_time_auth_required_to_deleted_in_min {
    type: median
    group_label: "Time Metrics"
    description: "Median Time in mins from `auth_required` to `auth_deleted`."
    sql: ${time_auth_required_to_deleted_in_sec}/60 ;;
    drill_fields: [detail*]
  }

  measure: median_time_still_in_auth_required_in_min {
    type: median
    group_label: "Time Metrics"
    description: "Median Time in minutes that the status has been `auth_required`."
    sql: ${time_still_in_auth_required_in_min} ;;
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

  }
