include: "../base/fact_api_ingestions.view.lkml"

view: +fact_api_ingestions {

  set: model_dimensions {
    fields: [
      dag_id,
      url,
      endpoint,
      request_method,
      error_message,
      operator,
      status_code,
      success,
      created_date,

    ]
  }
  measure: count_api_calls {
    group_label: "API calls measure"
    type: count_distinct
    sql: ${unique_key} ;;
    description: "Number of API calls made"
    drill_fields: [model_dimensions*]
  }
  measure: count_api_calls_success {
    group_label: "API calls measure"
    type: count_distinct
    filters: [success: "true"]
    sql: ${unique_key} ;;
    description: "Number of successful API calls made"
    drill_fields: [model_dimensions*]
  }

  measure: pct_api_calls_success {
    group_label: "API calls measure"
    type: number
    value_format_name: percent_2
    sql: ${count_api_calls_success} / nullif(${count_api_calls}, 0)  ;;
    description: "Percent of successful API calls"
    drill_fields: [model_dimensions*]
  }

  measure: count_data_providers {
    group_label: "API calls measure"
    type: count_distinct
    sql: ${operator} ;;
    description: "Number of unique data providers"
    drill_fields: [model_dimensions*]
  }

  measure: avg_response_time {
    group_label: "API calls measure"
    type: average
    sql: ${request_duration} ;;
    description: "Average time in seconds to complete API call"
    drill_fields: [model_dimensions*]
  }

  measure: sum_rows_retrieved {
    group_label: "API calls measure"
    type: sum
    sql: ${rows_retrieved} ;;
    description: "Number of rows retrieved"
    drill_fields: [model_dimensions*]
  }
}
