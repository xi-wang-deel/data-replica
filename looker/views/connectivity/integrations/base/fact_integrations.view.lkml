view: fact_integrations {
  sql_table_name:
    -- if dev -- dev_analytics.connectivity.fact_integrations
    -- if prod -- analytics.connectivity.fact_integrations
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:03/06/24;;
## Updated date:09/02/25;;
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
      integration_managed_by,
      build_method,
      is_activated,
      is_gp_synced,
      is_accounting_first_sync_within_first_week_since_connected,
      integration_created_at_date,
      integration_activated_at_date,
      integration_deleted_at_date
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

  dimension: integration_managed_by {
    type: string
    sql: ${TABLE}.integration_managed_by ;;
    description: "The team associated with the integration. Can be one of `api`, `connectors`, `strategic integrations`."
  }

  dimension: build_method {
    type: string
    sql: ${TABLE}.build_method ;;
    description: "The build method indicating the infrastructure used to build the integration.
    - `connectors`: using connectors infra
    - `direct`: the partner's public API
    - `partner based`: the partner using Deel API"
  }

  dimension: count_of_enabled_gp_entities {
    type: number
    sql: ${TABLE}.count_of_enabled_gp_entities ;;
    description: "Number of GP entities synced by the integration."
  }

  dimension: days_to_activation_from_first_invoice_due_date {
    type: number
    group_label: "Activation Timing"
    sql: ${TABLE}.days_to_activation_from_first_invoice_due_date ;;
    description: "Number of days from the organization's first invoice due date to when this integration was activated."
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

  dimension: is_accounting_first_sync_within_first_week_since_connected {
    type: yesno
    sql: ${TABLE}.is_accounting_first_sync_within_first_week_since_connected ;;
    description: "True if the first invoice or GL sync occurred within 1 week of integration connection."
  }

  dimension: is_accounting_first_sync_within_first_month_since_connected {
    type: yesno
    sql: ${TABLE}.is_accounting_first_sync_within_first_month_since_connected ;;
    description: "True if the first invoice or GL sync occurred within 1 month of integration connection."
  }

  dimension: is_activated_within_30d_of_first_invoice_due_date {
    type: yesno
    group_label: "Activation Timing"
    sql: ${TABLE}.is_activated_within_30d_of_first_invoice_due_date ;;
    description: "True if the integration was activated within 30 days of the organization's first invoice due date."
  }

  dimension: is_activated_within_90d_of_first_invoice_due_date {
    type: yesno
    group_label: "Activation Timing"
    sql: ${TABLE}.is_activated_within_90d_of_first_invoice_due_date ;;
    description: "True if the integration was activated within 90 days of the organization's first invoice due date."
  }

  dimension: is_first_accounting_activation_for_org {
    type: yesno
    group_label: "Activation Timing"
    sql: ${TABLE}.is_first_accounting_activation_for_org ;;
    description: "True if this is the first accounting integration activated for the organization."
  }

  dimension_group: org_first_invoice_due_date {
    type: time
    group_label: "Activation Timing"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.org_first_invoice_due_date ;;
    description: "The organization's first invoice due date, used as a reference point for timing analysis."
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

#}

}
