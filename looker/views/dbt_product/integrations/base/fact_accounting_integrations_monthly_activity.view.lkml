view: fact_accounting_integrations_monthly_activity {
  sql_table_name: dbt_deel_integrations.fact_accounting_integrations_monthly_activity ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:01/12/24;;
## Updated date:01/12/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [integration_id,
      organization_id,
      integration_name,
      integration_category,
      is_first_active_month,
      is_invoice_synced,
      is_auto_sync_enabled,
      is_active
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: activity_month {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    datatype: date
    sql: ${TABLE}.activity_month ;;
    description: "The month of activity."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: integration_id {
    hidden: yes
    type: string
    sql: ${TABLE}.integration_id ;;
    description: "Number ID of the integration."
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

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Flag whether the integration was active in a given month. Activity refers to the integration synced an invoice in a given month or has auto-sync enabled."
  }

  dimension: is_first_active_month {
    type: yesno
    sql: ${TABLE}.is_first_active_month ;;
    description: "Flag whether the month is the first active month for the integration."
  }

  dimension: is_invoice_synced {
    type: yesno
    sql: ${TABLE}.is_invoice_synced ;;
    description: "Flag whether the invoice was synced."
  }

  dimension: is_auto_sync_enabled {
    type: yesno
    sql: ${TABLE}.is_auto_sync_enabled ;;
    description: "Flag whether auto sync of invoices is enabled."
  }

#}

##################
#----MEASURES----#
##################

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

  measure: count_active_connected_organization {
    type: count_distinct
    filters: [is_active: "yes"]
    sql: ${organization_id} ;;
    description: "count of organizations that have activated an accounting integration, and enabled automatic transactions syncing or synced and invoice in the last month"
    drill_fields: [detail*]
  }

  measure: count_auto_sync_enabled_organization {
    type: count_distinct
    filters: [is_auto_sync_enabled: "yes"]
    sql: ${organization_id} ;;
    description: "count of organizations that enabled auto sync"
    drill_fields: [detail*]
  }

}
