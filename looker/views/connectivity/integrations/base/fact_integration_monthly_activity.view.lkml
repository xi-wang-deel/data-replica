view: fact_integration_monthly_activity {
  sql_table_name:
    -- if dev -- dev_analytics.connectivity.fact_integration_monthly_activity
    -- if prod -- analytics.connectivity.fact_integration_monthly_activity
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:03/14/24;;
## Updated date:03/14/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{
#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    primary_key: yes
    type: string
    sql: ${TABLE}.pk ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: integration_id {
    type: string
    sql: ${TABLE}.integration_id ;;
    description: "UUID of the integration."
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
    description: "The category of the integration.
    Can be e.g. `ats`, `accounting`, `calendar`, `company communications`, `expense management`, `hris` etc."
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

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Flag whether the integration is active in a given month.
    For ATS integrations 3-month rolling activity is applied. For other integrations, monthly activity is applied."
  }

  dimension: is_sync_based_integration {
    type: yesno
    sql: ${TABLE}.is_sync_based_integration ;;
    description: "Indicates whether the integration requires ongoing syncs (e.g. HRIS, ATS, Accounting)."
  }

  dimension: is_hris_gp_synced {
    type: yesno
    sql: ${TABLE}.is_hris_gp_synced ;;
    description: "True if any GP-related HRIS resources were synced in a month."
  }

  dimension: is_hris_non_gp_synced {
    type: yesno
    sql: ${TABLE}.is_hris_non_gp_synced ;;
    description: "True if any non-GP HRIS resources were synced in a month."
  }

  dimension: is_accounting_integration_churned {
    type: yesno
    sql: ${TABLE}.is_accounting_integration_churned ;;
    description: "True if the accounting integration churned after 3 consecutive inactive months."
  }

  dimension: is_accounting_integration_reactivated {
    type: yesno
    sql: ${TABLE}.is_accounting_integration_reactivated ;;
    description: "True only on the first active month after a churn."
  }

  dimension_group: activity_month {
    type: time
    sql: ${TABLE}.activity_month ;;
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    description: "The month of activity."

  }

  dimension: monthly_first_sync_date {
    type: date
    sql: ${TABLE}.monthly_first_sync_date ;;
    description: "Date when the integration was first synced in a given month."
  }

  dimension_group: first_active_month {
    type: time
    sql: ${TABLE}.first_active_month ;;
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    description: "The first month of activity."
  }

  dimension_group: last_active_month {
    type: time
    sql: ${TABLE}.last_active_month ;;
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    description: "The last month of activity."
  }

  dimension_group: deleted_month {
    type: time
    sql: ${TABLE}.deleted_month ;;
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    description: "The month when integration was deleted."
  }

  dimension: accounting_integration_churned_month {
    type: date
    sql: ${TABLE}.accounting_integration_churned_month ;;
    description: "Month when the accounting integration was flagged as churned."
  }

  dimension: enabled_closed_won_arr {
    type: number
    sql: ${TABLE}.enabled_closed_won_arr ;;
    description: "The amount of closed won ARR attributed to the customer activating an integration. The idea is that if a customer signs up for Deel, then within the first two months after onboarding activates an integration, then we say that the revenue from this deal was in part due to having this integration as the customer would not otherwise have signed the contract."
  }

#}

##################
#----MEASURES----#
##################

#{
#}

}
