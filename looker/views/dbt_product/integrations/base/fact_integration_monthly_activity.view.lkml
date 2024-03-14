view: fact_integration_monthly_activity {
  sql_table_name: dbt_deel_integrations.fact_integration_monthly_activity ;;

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
    Can be one of: `ats`, `accounting`, `calendar`, `company communications`, `equity`, `expense management`, `hris`, `sso` or `unknown`."
  }

  dimension: integration_built_by {
    type: string
    sql: ${TABLE}.integration_built_by ;;
    description: "Who built the integration. Can be `deel` or `partner`."
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Flag whether the integration is active in a given month.
    For ATS integrations 3-month rolling activity is applied. For other integrations, monthly activity is applied."
  }

  dimension: activity_month {
    type: date
    sql: ${TABLE}.activity_month ;;
    description: "The month of activity."
  }

  dimension: first_active_month {
    type: date
    sql: ${TABLE}.first_active_month ;;
    description: "The first month of activity."
  }

  dimension: last_active_month {
    type: date
    sql: ${TABLE}.last_active_month ;;
    description: "The last month of activity."
  }

  dimension: deleted_month {
    type: date
    sql: ${TABLE}.deleted_month ;;
    description: "The month when integration was deleted."
  }

#}

##################
#----MEASURES----#
##################

#{
#}

}
