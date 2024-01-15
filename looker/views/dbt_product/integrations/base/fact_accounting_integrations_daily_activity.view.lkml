view: fact_accounting_integrations_daily_activity {
  sql_table_name: dbt_deel_integrations.fact_accounting_integrations_daily_activity ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:01/15/24;;
## Updated date:01/15/24;;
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

  dimension: activity_date {
    type: date
    sql: ${TABLE}.activity_date ;;
    description: "The day of activity."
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
    Can be one of: `ats`, `bookkeeping`, `calendar`, `company communications`, `equity`, `expense management`, `hris`, `sso`."
  }

  dimension: is_connected {
    type: yesno
    sql: ${TABLE}.integration_connected_at > ${TABLE}.activity_date ;;
    description: "Flag whether the organization is connected at the activity date for the specific integration."
  }

  dimension: is_activated {
    type: yesno
    sql: ${TABLE}.integration_activated_at > ${TABLE}.activity_date ;;
    description: "Flag whether the organization is activated at the activity date for the specific integration."
  }

  dimension: is_auto_sync_enabled {
    type: yesno
    sql: ${TABLE}.is_auto_sync_enabled ;;
    description: "Flag whether auto sync of invoices is enabled."
  }

  dimension: is_synced_within_first_week_since_created {
    type: yesno
    sql: ${TABLE}.is_synced_within_first_week_since_created ;;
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
    description: "Timestamp when the integration was set up and ready to use."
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
    description: "Timestamp when the integration was considered to be activated.
    Activity or usage refers an integration with at least one invoice synced or auto-sync enabled."
  }

  dimension_group: first_invoice_synced_at {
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
    sql: ${TABLE}.first_invoice_synced_at ;;
    description: "Timestamp when the first invoice was synced by the integration."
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


#}

##################
#----MEASURES----#
##################

#{

  measure: count_organization {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "count distinct organizations"
  }

  measure: count_connected_organization {
    type: count_distinct
    filters: [is_connected: "yes"]
    sql: ${organization_id} ;;
    description: "count distinct connected organizations"
  }

  measure: count_activated_organization {
    type: count_distinct
    filters: [is_activated: "yes"]
    sql: ${organization_id} ;;
    description: "count distinct activated organizations"
  }

  measure: count_enabled_auto_sync_organization {
    type: count_distinct
    filters: [is_auto_sync_enabled: "yes"]
    sql: ${organization_id} ;;
    description: "count distinct organizations with auto sync enabled"
  }

  measure: count_synced_within_first_week_organization {
    type: count_distinct
    filters: [is_synced_within_first_week_since_created: "yes"]
    sql: ${organization_id} ;;
    description: "count of organizations that was synced an invoice within first week since it was created"
  }

  measure: pct_organization_synced_within_first_week_organization {
    type: number
    sql: ${count_synced_within_first_week_organization}/NULLIF(${count_connected_organization},0} ;;
    description: "Percentage of organization synced within first week of connection"
    value_format_name: "percent_1"
  }

  measure: count_enabled_auto_sync_and_synced_within_first_week_organization {
    type: count_distinct
    filters: [is_synced_within_first_week_since_created: "yes", is_auto_sync_enabled: "yes"]
    sql: ${organization_id} ;;
    description: "count of organizations that was synced an invoice within first week since it was created and enabled auto sync"
  }

#}

}
