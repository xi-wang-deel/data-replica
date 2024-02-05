view: fact_gp_integrations_sync_attempts {
  sql_table_name: dbt_deel_integrations.fact_gp_integrations_sync_attempts ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:02/05/24;;
## Updated date:02/05/24;;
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

  dimension: sync_attempt_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.sync_attempt_id ;;
    description: "UUID of the integration sync attempt."
  }

  dimension: integration_id {
    type: string
    sql: ${TABLE}.integration_id ;;
    description: "Number ID of the integration."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: gp_external_employee_id {
    type: string
    sql: ${TABLE}.gp_external_employee_id ;;
    description: "The external ID of the employee from the provider where GP data synced.
    Created as a surrogate key using integration_id and employee_id from the raw data."
  }

  dimension: integration_name {
    type: string
    sql: ${TABLE}.integration_name ;;
    description: "The name of the integrated tool. e.g. `Slack`, `Asana`"
  }

  dimension: sync_resource_type {
    type: string
    sql: ${TABLE}.sync_resource_type ;;
    description: "The type of resource associated with sync attempt e.g. `bill`"
  }

  dimension: error_message {
    type: string
    sql: ${TABLE}.error_message ;;
    description: "The error message for the sync attempts failed."
  }

  dimension: is_synced {
    type: yesno
    sql: ${TABLE}.is_synced ;;
    description: "Flag whether the resource was synced."
  }

  dimension: is_error {
    type: yesno
    sql: ${TABLE}.is_error ;;
    description: "Flag whether the sync attempt failed."
  }

  dimension_group: sync_attempt_created_at {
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
    sql: ${TABLE}.sync_attempt_created_at ;;
    description: "The timestamp when the row was created."
  }

  dimension_group: sync_attempt_updated_at {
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
    sql: ${TABLE}.sync_attempt_updated_at ;;
    description: "The timestamp when the row was updated."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_sync_attempt_id {
    type: count_distinct
    description: "count distinct sync attempt"
    sql: ${sync_attempt_id} ;;
  }

  measure: count_synced_attempt {
    type: count_distinct
    filters: [is_synced: "yes"]
    description: "count distinct successful sync attempt"
    sql: ${sync_attempt_id} ;;
  }

  measure: count_integration_id {
    type: count_distinct
    description: "count distinct integration id"
    sql: ${integration_id} ;;
  }

  measure: count_unique_employee_id {
    type: count_distinct
    description: "count distinct external employee id with sync attempts"
    sql: ${gp_external_employee_id} ;;
  }

  measure: count_synced_unique_employee_id {
    type: count_distinct
    filters: [is_synced: "yes"]
    description: "count distinct synced external employee id"
    sql: ${gp_external_employee_id} ;;
  }

  measure: count_unique_employee_id_synced_with_errors {
    type: count_distinct
    filters: [is_error: "yes"]
    description: "count distinct external employee id with sync errors"
    sql: ${gp_external_employee_id} ;;
  }

  measure: pct_employee_id_synced_with_errors {
    type: number
    description: "pct of external employee id with sync errors"
    value_format_name: percent_1
    sql: ${count_unique_employee_id_synced_with_errors}/${count_unique_employee_id} ;;
  }


#}

}
