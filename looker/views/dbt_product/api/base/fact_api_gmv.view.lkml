view: fact_api_gmv {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.fact_api_gmv
   -- if prod -- analytics.connectivity.fact_api_gmv
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:05/23/24;;
## Updated date:10/14/24;;
## Description:'This model returns GMV of transactions handled by Deel API. It includes various transactions like the amount of off-cycle payments, invoice adjustments, task payments or contract adjustments etc.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      api_resource,
      api_version,
      api_service,
      request_type,
      api_endpoint,
      gmv_amount_usd,
      request_id,
      organization_id
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.pk ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: request_id {
    type: string
    sql: ${TABLE}.request_id ;;
    description: "ID of the Deel API request. API request is a message sent by a client to Deel's API to request data or perform actions, allowing clients to integrate their internal tools with Deel. This enables customizable integrations for managing payroll and compliance operations more efficiently."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization who sent the request."
  }

  dimension: resource_id {
    type: string
    sql: ${TABLE}.resource_id ;;
    description: "ID of a specific resource returned in the API response."
  }

  dimension: hourly_report_id {
    type: string
    sql: ${TABLE}.hourly_report_id ;;
    description: "ID of the timesheet associated with API request, reference to `hourly_report_id`."
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform."
  }

  dimension: api_resource {
    type: string
    sql: ${TABLE}.api_resource ;;
    description: "Resource associated with the request. The resource refers to the specific data or functionality accessed through an API endpoint, like contracts, tasks, timesheets, or off-cycle payments."
  }

  dimension: api_version {
    type: string
    sql: ${TABLE}.api_version ;;
    description: "The API version used e.g. v1, v2 or v3."
  }

  dimension: api_service {
    type: string
    sql: ${TABLE}.api_service ;;
    description: "API service, can be external-api or backend-api."
  }

  dimension: request_type {
    type: string
    sql: ${TABLE}.request_type ;;
    description: "Type of API request. Can be one of the following: direct: request made without an OAuth client id. indirect: request made with an OAuth client id. internal: request having the internal header or internal endpoint."
  }

  dimension: api_endpoint {
    type: string
    sql: ${TABLE}.api_endpoint ;;
    description: "Raw endpoint of the request. An API endpoint is a specific URL where an API can receive requests and return responses."
  }

  dimension: gmv_amount_usd {
    type: number
    value_format_name: currency_value_format
    sql: round(${TABLE}.gmv_amount_usd,2) ;;
    description: "The total transaction value handled by Deel API in USD."
  }

  dimension_group: processed_at {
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
    sql: ${TABLE}.processed_at ;;
    description: "Timestamp when the transaction was processed. For activities like creating an off-cycle payment, task or invoice adjustment, it corresponds to the API request time, for GMV of the contracts created via API, it corresponds to the invoice issue time."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_requests {
    type: count_distinct
    sql: ${request_id} ;;
    description: "count unique Deel API requests"
    drill_fields: [detail*]
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "count unique organizations"
    drill_fields: [detail*]
  }

  measure: count_resources {
    type: count_distinct
    sql: ${resource_id} ;;
    description: "count unique resource id"
    drill_fields: [detail*]
  }

  measure: count_timesheets {
    type: count_distinct
    sql: ${hourly_report_id} ;;
    description: "count unique hourly report id"
    drill_fields: [detail*]
  }

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_oid} ;;
    description: "count unique contract oid"
    drill_fields: [detail*]
  }

  measure: sum_gmv_amount_usd {
    type: sum
    sql: ${gmv_amount_usd} ;;
    value_format_name: currency_value_format
    description: "total amount of GMV in USD handled by Deel API"
    drill_fields: [detail*]
  }

#}

}
