include: "/looker/views/dbt_admin/base/fact_dbt_executions_models_enriched.view.lkml"

view: +fact_dbt_executions_models_enriched {

  set: invocation_dimensions {
    fields: [
      invocation_started_date,
      invocation_id,
      dag_id,
      is_invocation_success
    ]
  }

  set: model_dimensions {
    fields: [
      model_started_date,
      invocation_id,
      database,
      schema,
      model,
      group_name,
      is_model_success,
    ]
  }

  set: test_dimensions {
    fields: [
      model_started_date,
      invocation_id,
      model,
      database,
      schema,
      group_name,
      node_id,
      execution_status,
      error_message,
      error_result
    ]
  }

  dimension: total_run_time_mins_dbt {
    group_label: "Node Dimensions"
    type: number
    value_format: "0.00"
    sql: ${TABLE}.total_run_time_seconds_dbt / 60 ;;
    description: "The time the node took to run in dbt, in minutes"
  }

  dimension: total_invocation_run_time_mins_dbt {
    group_label: "Invocation Dimensions"
    type: number
    value_format: "0.00"
    sql: ${TABLE}.total_invocation_run_time_seconds_dbt / 60 ;;
    description: "The time the invocation took to run in dbt, in minutes. Taking the start and end times of the run to calculate a difference in minutes"
  }

  measure: count_invocations {
    group_label: "Invocation Measures"
    type: count_distinct
    sql: ${invocation_id} ;;
    description: "Distinct count of invocations"
    drill_fields: [invocation_dimensions*, count_models_success, count_models_error, count_models_failed_tests, count_models_skipped, count_models_skipped]
  }

  measure: count_invocations_failed {
    group_label: "Invocation Measures"
    type: count_distinct
    filters: [is_invocation_success: "no"]
    sql: ${invocation_id} ;;
    description: "Distinct count of invocations that have all models and tests with a status of success, pass, warn"
    drill_fields: [invocation_dimensions*, count_models_success, count_models_error, count_models_failed_tests, count_models_skipped, count_models_skipped]
  }

  measure: count_invocations_success {
    group_label: "Invocation Measures"
    type: count_distinct
    filters: [is_invocation_success: "yes"]
    sql: ${invocation_id} ;;
    description: "Distinct count of invocations that have at least one model or test that failed or skipped"
    drill_fields: [invocation_dimensions*, count_models_success, count_models_error, count_models_failed_tests, count_models_skipped, count_models_skipped]
  }

  measure: pct_invocations_success {
    group_label: "Invocation Measures"
    type: number
    value_format_name: percent_2
    sql: ${count_invocations_success} / nullif(${count_invocations}, 0)  ;;
    description: "Percent of invocations that had all models and tests executed successfully"
  }

  dimension: model_invocation_id {
    hidden: yes
    type: string
    sql: ${model} || ${invocation_id} ;;
  }

  measure: count_models_success {
    group_label: "Model Measures"
    type: count_distinct
    filters: [is_model_success: "yes"]
    sql: ${model_invocation_id} ;;
    description: "Distinct count of model executions that finishes successfully as well as its child tests"
    drill_fields: [model_dimensions*]
  }

  measure: count_models_error {
    group_label: "Model Measures"
    type: count_distinct
    filters: [execution_status: "error"]
    sql: ${model_invocation_id} ;;
    description: "Distinct count of model executions with an error status"
    drill_fields: [model_dimensions*, error_message, error_result]
  }

  measure: count_models_failed_tests {
    group_label: "Model Measures"
    type: count_distinct
    filters: [has_failing_tests: "yes"]
    sql: ${model_invocation_id} ;;
    description: "Distinct count of model executions with a failing child test"
    drill_fields: [model_dimensions*, count_tests_error, count_tests_fail]
  }

  measure: count_models_skipped {
    group_label: "Model Measures"
    type: count_distinct
    filters: [execution_status: "skipped"]
    sql: ${model_invocation_id} ;;
    description: "Distinct count of model executions with an skipped status"
    drill_fields: [model_dimensions*]
  }

  measure: count_models_total {
    group_label: "Model Measures"
    type: count_distinct
    sql: ${model_invocation_id} ;;
    description: "Distinct count of model executions"
    drill_fields: [model_dimensions*]
  }

  measure: pct_model_success {
    group_label: "Model Measures"
    type: number
    value_format_name: percent_2
    sql: ${count_models_success} / nullif(${count_models_total}, 0)  ;;
    description: "Percent of dbt models that executed successfully"
  }

  measure: count_tests_fail {
    group_label: "Test Measures"
    type: count
    filters: [execution_status: "fail", resource_type: "test"]
    description: "Count of tests with a status of fail"
    drill_fields: [test_dimensions*]
  }

  measure: count_tests_error {
    group_label: "Test Measures"
    type: count
    filters: [execution_status: "error", resource_type: "test"]
    description: "Count of tests with a status of error"
    drill_fields: [test_dimensions*]
  }

  measure: count_tests_skipped {
    group_label: "Test Measures"
    type: count
    filters: [execution_status: "skipped", resource_type: "test"]
    description: "Count of tests with a status of skipped"
    drill_fields: [test_dimensions*]
  }

  measure: count_tests_warn {
    group_label: "Test Measures"
    type: count
    filters: [execution_status: "warn", resource_type: "test"]
    description: "Count of tests with a status of warn"
    drill_fields: [test_dimensions*]
  }

  measure: count_tests_pass {
    group_label: "Test Measures"
    type: count
    filters: [execution_status: "pass", resource_type: "test"]
    description: "Count of tests with a status of pass"
    drill_fields: [test_dimensions*]
  }

  measure: count_tests_total {
    group_label: "Test Measures"
    type: count
    filters: [resource_type: "test"]
    description: "Count of tests executed"
    drill_fields: [test_dimensions*]
  }

  measure: avg_model_run_time_seconds_dbt {
    group_label: "Model Measures"
    type: average
    filters: [resource_type: "model, snapshot"]
    sql: ${TABLE}.total_run_time_seconds_dbt ;;
    value_format: "0.00"
    description: "Average run time for the dbt model or snapshot, does not include tests"
    drill_fields: [model_started_date, invocation_id, model, database, schema, group_name, total_run_time_seconds_dbt]
  }

  measure: avg_model_run_time_mins_dbt {
    group_label: "Model Measures"
    type: average
    filters: [resource_type: "model, snapshot"]
    sql: ${total_run_time_mins_dbt} ;;
    value_format: "0.00"
    description: "Average run time for the dbt model or snapshot (in minutes), does not include tests"
    drill_fields: [model_started_date, invocation_id, model, database, schema, group_name, total_run_time_seconds_dbt]
  }

  measure: avg_total_invocation_run_time_seconds_dbt {
    group_label: "Invocation Measures"
    type: average_distinct
    sql_distinct_key: ${invocation_id} ;;
    sql: ${TABLE}.total_invocation_run_time_seconds_dbt ;;
    value_format: "0.00"
    description: "Average run time for the dbt invocation"
    drill_fields: [invocation_dimensions*, total_invocation_run_time_seconds_dbt]
  }

  measure: avg_total_invocation_run_time_mins_dbt {
    group_label: "Invocation Measures"
    type: average_distinct
    sql_distinct_key: ${invocation_id} ;;
    sql: ${total_invocation_run_time_mins_dbt} ;;
    value_format: "0.00"
    description: "Average run time for the dbt invocation (in minutes)"
    drill_fields: [invocation_dimensions*, total_invocation_run_time_seconds_dbt]
  }

}
