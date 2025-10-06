view: fact_api_requests {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.fact_api_requests
   -- if prod -- analytics.connectivity.fact_api_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:04/23/24;;
## Updated date:10/14/24;;
## Description:'This model returns API requests (calls) to Deel API, with one row per request.';;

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

  dimension: request_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.request_id ;;
    description: "ID of the Deel API request.
    An API request is a message sent by a client to Deel's API to request data or perform actions, allowing clients to integrate their internal tools with Deel. This enables customizable integrations for managing payroll and compliance operations more efficiently. For more info [here](https://developer.deel.com/docs/welcome)."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization who sent the request."
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "ID of the user who sent the request."
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "ID of the profile who sent the request."
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform."
  }

  dimension: hris_profile_id {
    type: string
    sql: ${TABLE}.hris_profile_id ;;
    description: "ID of the HRIS profile, referencing to `id` or `oid` in the `deel_public.hris_profiles` table."
  }

  dimension: oauth_client_id {
    type: string
    sql: ${TABLE}.oauth_client_id ;;
    description: "ID of the OAuth client app."
  }

  dimension: resource_id {
    type: string
    sql: ${TABLE}.resource_id ;;
    description: "ID of a specific resource returned in the API response."
  }

  dimension: worker_id {
    type: string
    sql: ${TABLE}.worker_id ;;
    description: "ID of the worker (employee) associated with the API request."
  }

  dimension: resource {
    type: string
    sql: ${TABLE}.resource ;;
    description: "Resource associated with the request.
    The resource refers to the specific data or functionality accessed through an API endpoint, like contracts, tasks, timesheets, or off-cycle payments.
    The resource mapping is mainly done by grouping the `raw_endpoint ` based on the prefix names. For API reference check [here](https://developer.deel.com/reference/)."
  }

  dimension: method {
    type: string
    sql: ${TABLE}.method ;;
    description: "Method of the request.
    The method specifies the type of action to be performed on the API endpoint, such as get, post, put, or delete. For more info [here](https://developer.deel.com/docs/requests-1)."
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
    description: "Type of API request. Can be one of:
    - `direct`: request made without an OAuth client id
    - `indirect`: request made with an OAuth client id
    - `internal`: request having the internal header or internal endpoint"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type e.g. ic, eor, hris etc."
  }

  dimension: status_code_category {
    type: string
    sql: ${TABLE}.status_code_category ;;
    description: "Category of HTTP status codes.
    - 2xx: successful responses
    - 4xx: client-side errors
    - 5xx: server-side errors"
  }

  dimension: api_base_url {
    type: string
    sql: ${TABLE}.api_base_url ;;
    description: "Base url of the request.  
    The base URL is the starting point for all API requests, providing the root domain where API endpoints are located."
  }

  dimension: api_endpoint {
    type: string
    sql: ${TABLE}.api_endpoint ;;
    description: "Raw endpoint of the request.
    An API endpoint is a specific URL where an API can receive requests and return responses."
  }

  dimension: status_code {
    type: number
    sql: ${TABLE}.status_code ;;
    description: "Status code of the request, such as 200 for successful requests, 400 for client errors, and 500 for server errors. For more info [here](https://developer.deel.com/docs/http-statuses-1#http-status-code-summary)."
  }

  dimension: is_success {
    type: yesno
    sql: ${TABLE}.is_success ;;
    description: "Whether the request was successful, true when `status_code` is 201 or 200."
  }

  dimension: is_contract_created {
    type: yesno
    sql: ${TABLE}.is_contract_created ;;
    description: "Flag whether a contract is created via Deel API."
  }

  dimension: is_contract_terminated {
    type: yesno
    sql: ${TABLE}.is_contract_terminated ;;
    description: "Flag whether a contract is terminated via Deel API."
  }

  dimension: is_employee_cost_calculator {
    type: yesno
    sql: ${TABLE}.is_employee_cost_calculator ;;
    description: "Flag whether the employee cost calculator is used via Deel API."
  }

  dimension: is_adjustment {
    type: yesno
    sql: ${TABLE}.is_adjustment ;;
    description: "Flag whether Adjustments API is called. Adjustments can be additions or deductions like bonuses, expenses, or custom adjustments specific to an organization."
  }

  dimension_group: requested_at {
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
    sql: ${TABLE}.requested_at ;;
    description: "Timestamp when the API request occured."
  }

  dimension_group: response_at {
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
    sql: ${TABLE}.response_at ;;
    description: "Timestamp when the API request responded."
  }

  dimension_group: dbt_processed_at {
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
    sql: ${TABLE}.dbt_processed_at ;;
    description: "Timestamp when the row was processed by dbt."
  }

#}

##################
#----MEASURES----#
##################

#{
#}

}
