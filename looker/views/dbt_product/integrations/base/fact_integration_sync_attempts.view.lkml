view: fact_integration_sync_attempts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_integrations.fact_integration_sync_attempts
    -- if prod -- analytics.dbt_deel_integrations.fact_integration_sync_attempts
    ;;

##################
#---VIEW ADMIN---#
##################

#{

  ## Owner:'MARCO_MONG' ;;
  ## Created date:01/25/24;;
  ## Updated date:01/25/24;;
  ## Description:'This table returns sync attempts of Accounting and HRIS integrations. One row per sync attempt. ';;

  #}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [sync_attempt_id,
      integration_id,
      organization_id,
      integration_name,
      integration_category,
      sync_resource_type,
      is_synced,
      is_error
    ]
  }

  #}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    type: string
    primary_key: yes
    sql: ${TABLE}.pk ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: sync_attempt_id {
    type: string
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

  dimension: integration_name {
    type: string
    sql: ${TABLE}.integration_name ;;
    description: "The name of the integrated tool. e.g. `Slack`, `Asana`"
  }

  dimension: integration_category {
    type: string
    sql: ${TABLE}.integration_category ;;
    description: "The category of the integration.
    Can be one of: `ats`, `accounting`, `calendar`, `company communications`, `equity`, `expense management`, `hris`, `sso` or `unknown`."
  }

  dimension: sync_resource_type {
    type: string
    sql: ${TABLE}.sync_resource_type ;;
    description: "The type of resource associated with sync attempt e.g. `bill`"
  }

  dimension: error_message {
    type: string
    sql: ${TABLE}.error_message ;;
    description: "The error message for the sync attempt failed."
  }

  dimension: is_synced {
    type: yesno
    sql: ${TABLE}.is_synced ;;
    description: "Flag whether the resource was synced."
  }

  dimension: is_error {
    type: yesno
    sql: ${TABLE}.is_error ;;
    description: "Flag whether the sync attempt failed with an error. Note that sync failures might occur without an error, if certain configurations (like email or employee name) aren't set by the client."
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

  measure: count_sync_attempts {
    type: count
    description: "Count number of sync attempts"
    drill_fields: [detail*]
  }

  measure: count_sync_errors {
    type: count
    description: "Count number of sync errors"
    filters: [is_error: "yes"]
    drill_fields: [detail*]
  }

  measure: number_of_integrations_with_sync_attempts {
    group_label: "Count integrations"
    description: "count unique integrations sync attempts"
    type: count_distinct
    sql: ${integration_id};;
    drill_fields: [detail*]
  }

  measure: number_of_integrations_synced {
    group_label: "Count integrations"
    type: count_distinct
    description: "count unique integrations with succesful syncs"
    filters: [is_error: "no"]
    sql: ${integration_id};;
    drill_fields: [detail*]
  }

  measure: number_of_integrations_with_sync_errors {
    group_label: "Count integrations"
    type: count_distinct
    description: "count unique integrations with sync errors"
    filters: [is_error: "yes"]
    sql: ${integration_id};;
    drill_fields: [detail*]
  }

  measure: count_orgs_with_sync_attempts {
    group_label: "Count organizations"
    type: count_distinct
    description: "count unique organizations with sync attempts"
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_orgs_with_succesful_sync {
    group_label: "Count organizations"
    type: count_distinct
    description: "count unique organizations with successful syncs"
    filters: [is_error: "no"]
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: count_orgs_with_sync_errors {
    group_label: "Count organizations"
    type: count_distinct
    description: "count unique organizations with sync errors"
    filters: [is_error: "yes"]
    sql: ${organization_id};;
    drill_fields: [detail*]
  }

  measure: avg_error_per_integration {
    group_label: "Sync error rate"
    type: number
    description: "Number of sync errors per integrations with sync attempts"
    value_format_name: "decimal_2"
    sql: ${count_sync_errors}/${number_of_integrations_with_sync_attempts};;
    drill_fields: [detail*]
  }

  measure: avg_error_per_successful_integration {
    group_label: "Sync error rate"
    type: number
    description: "Number of sync errors per successful integrations"
    value_format_name: "decimal_2"
    sql: ${count_sync_errors}/${number_of_integrations_synced};;
    drill_fields: [detail*]
  }



  #}

}
