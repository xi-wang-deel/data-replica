view: tmp_fact_integrations {
  sql_table_name: dbt_deel_integrations.tmp_fact_integrations ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:03/06/24;;
## Updated date:03/06/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      integration_id,
      organization_id,
      gp_legal_entity_ids,
      integration_name,
      integration_built_by,
      is_activated,
      is_gp_synced,
      is_invoice_synced_within_first_week_since_created,
      is_deleted,
      integration_created_at_date,
      integration_activated_at_date,
      integration_deleted_at_date,
      day_diff_from_created_to_activated
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "The unique ID of the table."
  }

  dimension: integration_id {
    type: string
    sql: ${TABLE}.integration_id ;;
    description: "UUID of the integration."
  }

  dimension: organization_uuid {
    type: string
    sql: ${TABLE}.organization_uuid ;;
    description: "The UUID of each organization in the Deel platform."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: gp_legal_entity_ids {
    type: string
    sql: ${TABLE}.gp_legal_entity_ids ;;
    description: "The IDs of legal entitites in array, associated with the integration."
  }

  dimension: integration_name {
    type: string
    sql: ${TABLE}.integration_name ;;
    description: "The name of the integration. e.g. `slack`, `bamboohr`, `xero` etc."
  }

  dimension: integration_category {
    type: string
    sql: ${TABLE}.integration_category ;;
    description: "The category of the integration.
    Can be one of: `ats`, `accounting`, `calendar`, `company communications`, `equity`, `expense management`, `hris`, `sso` or `unknown`."
  }

  dimension: integration_built_by {
    type: string
    sql: ${TABLE}.integration_built_by ;;
    description: "Who built the integration. Can be `deel` or `partner`."
  }

  dimension: is_activated {
    type: yesno
    sql: ${TABLE}.is_activated ;;
    description: "Flag whether the integration is activated."
  }

  dimension: is_gp_synced {
    type: yesno
    sql: ${TABLE}.is_gp_synced ;;
    description: "Flag whether the integration is synced any GP item. Note that only hris integrations can sync GP items."
  }

  dimension: is_invoice_synced_within_first_week_since_created {
    type: yesno
    sql: ${TABLE}.is_invoice_synced_within_first_week_since_created ;;
    description: "Flag whether integration was synced an invoice within first week since it was created."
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
    description: "The timestamp when the row was created."
  }

  dimension_group: integration_connected_at {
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
    sql: ${TABLE}.integration_connected_at ;;
    description: "Timestamp when the integration was connected."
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
    description: "The timestamp when the integration was activated (first used)."
  }

  dimension_group: integration_deleted_at {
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
    sql: ${TABLE}.integration_deleted_at ;;
    description: "The timestamp when the row was deleted in the source table."
  }

  dimension: day_diff_from_created_to_activated {
    type: number
    sql: TIMEDIFF('day',${integration_created_at_raw}, ${integration_activated_at_raw}) ;;
    description: "Integration time to value metric. The day difference between the integration is created and activated aka time when integration was first used"
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}.integration_deleted_at is not null ;;
    description: "Flag whether the integration is deleted."
  }

  dimension_group: fivetran_synced_at {
    hidden: yes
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
    sql: ${TABLE}.fivetran_synced_at ;;
    description: "The UTC timestamp when Fivetran last successfully synced the row."
  }

  dimension: integration_details {
    hidden: yes
    type: string
    sql: ${TABLE}.integration_details ;;
    description: "Details of the integration in json, storing data for audit purposes."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_integration {
    type: count_distinct
    description: "count unique integrations"
    sql: ${integration_id};;
    drill_fields: [detail*]
  }

  measure: count_activated_integration {
    type: count_distinct
    description: "count unique integrations with activated timestamp"
    sql: ${integration_id};;
    filters: [is_activated: "yes"]
    drill_fields: [detail*]
  }

  measure: count_activated_accounting_integration {
    type: count_distinct
    description: "count unique integrations with activated timestamp"
    sql: ${integration_id};;
    filters: [is_activated: "yes",integration_category: "accounting"]
    drill_fields: [detail*]
  }

  measure: count_deleted_integration {
    type: count_distinct
    description: "count unique deleted integrations"
    sql: ${integration_id};;
    filters: [is_deleted: "yes"]
    drill_fields: [detail*]
  }

  measure: count_invoice_synced_within_first_week_integration {
    type: count_distinct
    description: "count unique integrations"
    sql: ${integration_id};;
    filters: [is_invoice_synced_within_first_week_since_created: "yes", is_activated: "yes",integration_category: "accounting"]
    drill_fields: [detail*]
  }

  measure: perc_accounting_integrations_with_invoice_synced_within_first_week {
    type: number
    description: "count unique integrations"
    sql:  iff(${count_activated_accounting_integration} > 0, ${count_invoice_synced_within_first_week_integration}/${count_activated_accounting_integration}, NULL);;
    value_format_name: percent_1
    drill_fields: [detail*]
  }

  measure: count_organization {
    type: count_distinct
    description: "count unique organizations"
    sql: ${organization_uuid};;
    drill_fields: [detail*]
  }

  measure: count_integration_category {
    type: count_distinct
    description: "count unique integration categories"
    sql: ${integration_category};;
    drill_fields: [detail*]
  }

  measure: avg_integration_ttv {
    type: average
    description: "the average day differences between created time to activated time of integrations"
    sql: ${day_diff_from_created_to_activated};;
    drill_fields: [detail*]
  }

  measure: median_integration_ttv {
    type: median
    description: "the median day differences between created time to activated time of integrations"
    sql: ${day_diff_from_created_to_activated};;
    drill_fields: [detail*]
  }

#}

}
