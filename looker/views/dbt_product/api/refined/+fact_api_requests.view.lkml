include:  "/looker/views/dbt_product/api/base/fact_api_requests.view.lkml"
view: +fact_api_requests {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-04-24
## Updated date: yyyy-mm-dd


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
#}

#########################
#-------PARAMETERS------#
#########################

  parameter: group_by_parameter {
    type: string
    allowed_value: {
      label: "No Group"
      value: "No Group"
    }
    allowed_value: {
      label: "Request Type"
      value: "Request Type"
    }
    allowed_value: {
      label: "Resource"
      value: "Resource"
    }
    allowed_value: {
      label: "Method"
      value: "Method"
    }

    allowed_value: {
      label: "Status Code"
      value: "Status Code"
    }
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: is_2xx_status_code {
    type: yesno
    sql: ${TABLE}.status_code like '2%';;
    description: "Is Status code of the request are 2xx "
  }

  dimension: is_4xx_status_code {
    type: yesno
    sql: ${TABLE}.status_code like '4%';;
    description: "Is Status code of the request are 4xx "
  }

  dimension: is_5xx_status_code {
    type: yesno
    sql: ${TABLE}.status_code like '5%';;
    description: "Is Status code of the request are 5xx "
  }

  dimension: group_by_dimension {
    type: string
    sql: CASE
    WHEN {% parameter group_by_parameter %} = 'Request Type'
      THEN ${request_type}
    WHEN {% parameter group_by_parameter %} = 'Resource'
      THEN ${resource}
    WHEN {% parameter group_by_parameter %} = 'Method'
      THEN ${method}
    WHEN {% parameter group_by_parameter %} = 'Status Code'
      THEN cast(${status_code} as string)
    END;;
    description: "Used for dashboard and reporting"
  }


#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_requests {
    type: count_distinct
    sql: ${request_id} ;;
    description: "Count number of requests"
  }

  measure: count_2xx_requests {
    type: count_distinct
    group_label: "status code count"
    filters: [is_2xx_status_code: "yes"]
    sql: ${request_id} ;;
    description: "Count number of 2xx status code requests"
  }

  measure: count_4xx_requests {
    type: count_distinct
    group_label: "status code count"
    filters: [is_4xx_status_code: "yes"]
    sql: ${request_id} ;;
    description: "Count number of 4xx status code requests"
  }

  measure: count_5xx_requests {
    type: count_distinct
    group_label: "status code count"
    filters: [is_5xx_status_code: "yes"]
    sql: ${request_id} ;;
    description: "Count number of 5xx status code requests"
  }

  measure: perc_2xx_requests {
    type: number
    group_label: "status code count"
    sql: ${count_2xx_requests}/${count_requests} ;;
    value_format_name: "percent_1"
    description: "percentage requests with 2xx"
  }

  measure: perc_4xx_requests {
    type: number
    group_label: "status code count"
    sql: ${count_4xx_requests}/${count_requests} ;;
    value_format_name: "percent_1"
    description: "percentage requests with 4xx"
  }

  measure: perc_5xx_requests {
    type: number
    group_label: "status code count"
    sql: ${count_5xx_requests}/${count_requests} ;;
    value_format_name: "percent_1"
    description: "percentage requests with 5xx"
  }

  measure: count_contracts_created {
    group_label: "contract metrics"
    type: count_distinct
    filters: [is_contract_created: "yes"]
    description: "number of contracts created via Deel API"
    sql: ${request_id} ;;
  }

  measure: count_contracts_terminated {
    group_label: "contract metrics"
    type: count_distinct
    filters: [is_contract_terminated: "yes"]
    description: "number of contracts terminated via Deel API"
    sql: ${request_id} ;;
  }

  measure: count_employee_cost_calculator_used {
    type: count_distinct
    filters: [is_employee_cost_calculator: "yes"]
    description: "number of times the employee cost calculator is used via Deel API"
    sql: ${request_id} ;;
  }

  measure: count_adjustments {
    type: count_distinct
    filters: [is_adjustment: "yes"]
    description: "number of times Adjustments API is called"
    sql: ${request_id} ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
