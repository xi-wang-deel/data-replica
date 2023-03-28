view: fact_dbt_model_executions {
  sql_table_name: "DBT_ADMIN"."FACT_DBT_MODEL_EXECUTIONS"
    ;;


  dimension: database {
    type: string
    sql: ${TABLE}."DATABASE" ;;
  }

  dimension_group: dbt_run_completed {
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
    sql: ${TABLE}."DBT_RUN_COMPLETED_AT" ;;
  }

  dimension_group: dbt_run_started {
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
    sql: ${TABLE}."DBT_RUN_STARTED_AT" ;;
  }

  dimension: folder {
    type: string
    sql: ${TABLE}."FOLDER" ;;
  }

  dimension: invocation_id {
    type: string
    sql: ${TABLE}."INVOCATION_ID" ;;
  }

  dimension: materialization {
    type: string
    sql: ${TABLE}."MATERIALIZATION" ;;
  }

  dimension: model {
    type: string
    sql: ${TABLE}."MODEL" ;;
    link: {
      label: "Model Deep-Dive"
      url: "https://deel.cloud.looker.com/dashboards/1526?Dbt+Run+Started+Date={{ _filters['fact_dbt_model_executions.dbt_run_started_date'] | url_encode }}&Breakdown+Parameter={{ _filters['fact_dbt_model_executions.breakdown_parameter'] | url_encode }}&Resource+Type={{ _filters['fact_dbt_model_executions.resource_type'] | url_encode }}&Model={{ value }}"
    }
  }

  dimension_group: query_completed {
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
    sql: ${TABLE}."QUERY_COMPLETED_AT" ;;
  }

  dimension_group: query_started {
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
    sql: ${TABLE}."QUERY_STARTED_AT" ;;
  }

  dimension: schema {
    type: string
    sql: ${TABLE}."SCHEMA" ;;
    link: {
      label: "Schema Deep-Dive"
      url: "https://deel.cloud.looker.com/dashboards/1526?Dbt+Run+Started+Date={{ _filters['fact_dbt_model_executions.dbt_run_started_date'] | url_encode }}&Breakdown+Parameter={{ _filters['fact_dbt_model_executions.breakdown_parameter'] | url_encode }}&Resource+Type={{ _filters['fact_dbt_model_executions.resource_type'] | url_encode }}&Schema={{ value }}"
    }
  }

  dimension: tags {
    type: string
    sql: ${TABLE}."TAGS" ;;
  }

  dimension: frequency {
    type: string
    sql:
    case when array_contains('daily'::variant, ${tags})
      or array_contains('attribution_model'::variant, ${tags})
      or array_contains('google'::variant, ${tags})
      or array_contains('linkedin'::variant, ${tags})
      or array_contains('bing'::variant, ${tags})
      or array_contains('facebook'::variant, ${tags})
      or array_contains('salesforce'::variant, ${tags})
    then 'Daily'
    when array_contains('hourly'::variant, ${tags})
      or array_contains('airflow'::variant, ${tags})
      or ${resource_type} = 'snapshot'
    then 'Hourly'
    when array_contains('jira'::variant, ${tags})
      or array_contains('playvox'::variant, ${tags})
      or array_contains('zendesk_support'::variant, ${tags})
      or array_contains('zendesk_api_audits'::variant, ${tags})
      or array_contains('zendesk_metric_events'::variant, ${tags})
    then 'Hourly++'
    when ${resource_type} = 'test' then 'test'
    end ;;
  }

  dimension: warehouse_name {
    type: string
    sql: ${TABLE}."WAREHOUSE_NAME" ;;
  }

  dimension: resource_type {
    type: string
    sql: ${TABLE}."RESOURCE_TYPE" ;;
  }

  dimension: depends_on_nodes {
    type: string
    sql: ${TABLE}."DEPENDS_ON_NODES" ;;
  }

  dimension: warehouse_size {
    type: string
    sql: ${TABLE}."WAREHOUSE_SIZE" ;;
  }

  parameter: breakdown_parameter {
    type: string
    allowed_value: {
      value: "Frequency"
    }
    allowed_value: {
      value: "Warehouse Size"
    }
    allowed_value: {
      value: "Database"
    }
    allowed_value: {
      value: "Materialization"
    }
    allowed_value: {
      value: "Resource Type"
    }
    allowed_value: {
      value: "No Breakdown"
    }
  }

  dimension: breakdown {
    type: string
    sql: case when {% parameter breakdown_parameter %} = 'Frequency' then ${frequency}
      when {% parameter breakdown_parameter %} = 'Warehouse Size' then ${warehouse_size}
      when {% parameter breakdown_parameter %} = 'Database' then ${database}
      when {% parameter breakdown_parameter %} = 'Materialization' then ${materialization}
      when {% parameter breakdown_parameter %} = 'Resource Type' then ${resource_type}
      when {% parameter breakdown_parameter %} = 'No Breakdown' then null
      end
    ;;
  }

  # Measures

  measure: num_model_executions {
    type: count
    drill_fields: [warehouse_name]
  }

  measure: num_invocations {
    type: count_distinct
    sql: ${invocation_id} ;;
  }

  measure: num_models {
    type: count_distinct
    sql: ${model} ;;
  }

  measure: total_runtime_seconds_dbt {
    type: sum
    sql: ${TABLE}."TOTAL_RUN_TIME_SECONDS_DBT" ;;
    value_format_name: decimal_1
  }

  measure: total_runtime_seconds_snowflake {
    type: sum
    sql: ${TABLE}."TOTAL_RUN_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_1
  }

  measure: avg_runtime_dbt_secs {
    type: number
    sql: 1.0 * ${total_runtime_seconds_dbt} / nullif(${num_invocations}, 0) ;;
    value_format_name: decimal_1
  }

  measure: avg_runtime_dbt_mins {
    type: number
    sql: ${avg_runtime_dbt_secs} / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: total_runtime_minutes_dbt {
    type: number
    sql: ${total_runtime_seconds_dbt} / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: total_runtime_minures_snowflake {
    type: number
    sql: ${total_runtime_seconds_snowflake} / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: total_runtime_snowflake_hours {
    type: number
    sql: ${total_runtime_seconds_dbt} / 60.0 / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: total_runtime_hours_snowflake {
    type: number
    sql: ${total_runtime_seconds_snowflake} / 60.0 / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: avg_runtime_per_model_snowflake_secs {
    type: number
    sql: 1.0 * ${total_runtime_seconds_snowflake} / (nullif(${num_models} * ${num_invocations}, 0)) ;;
    value_format_name: decimal_1
  }

  measure: bytes_scanned {
    group_label: "Snowflake Details"
    type: sum
    sql: ${TABLE}."BYTES_SCANNED" ;;
  }

  measure: bytes_written {
    group_label: "Snowflake Details"
    type: sum
    sql: ${TABLE}."BYTES_WRITTEN" ;;
  }

  measure: compute_cost {
    group_label: "Snowflake Costs"
    type: sum
    sql: ${TABLE}."COMPUTE_COST" ;;
    value_format_name: usd
  }

  measure: cloud_services_cost {
    group_label: "Snowflake Costs"
    type: sum
    sql: ${TABLE}."CLOUD_SERVICES_COST" ;;
    value_format_name: usd
  }

  measure: total_cost {
    group_label: "Snowflake Costs"
    type: number
    sql: ${compute_cost} + ${cloud_services_cost} ;;
    value_format_name: usd
  }

  measure: cloud_services_credits_used {
    type: sum
    hidden: yes
    sql: ${TABLE}."CLOUD_SERVICES_CREDITS_USED" ;;
    value_format_name: decimal_2
  }

  measure: partitions_scanned {
    group_label: "Snowflake Details"
    type: sum
    sql: ${TABLE}."PARTITIONS_SCANNED" ;;
  }

  measure: rows_produced {
    group_label: "Snowflake Details"
    type: sum
    sql: ${TABLE}."ROWS_PRODUCED" ;;
  }

  measure: partitions_total {
    group_label: "Snowflake Details"
    type: sum
    sql: ${TABLE}."PARTITIONS_TOTAL" ;;
  }

  measure: compilation_time_seconds_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."COMPILATION_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
  }

  measure: compilation_time_minutes_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."COMPILATION_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: compilation_time_hours_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."COMPILATION_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: execution_time_seconds_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."EXECUTION_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
  }

  measure: execution_time_minutes_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."EXECUTION_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: execution_time_hours_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."EXECUTION_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
    value_format_name: decimal_1
  }


  measure: queued_overload_time_seconds_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."QUEUED_OVERLOAD_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
  }

  measure: queued_overload_time_minutes_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."QUEUED_OVERLOAD_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: queued_overload_time_hours_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."QUEUED_OVERLOAD_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: queued_provisioning_time_seconds_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."QUEUED_PROVISIONING_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
  }

  measure: queued_provisioning_time_minutes_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."QUEUED_PROVISIONING_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: queued_provisioning_time_hours_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."QUEUED_PROVISIONING_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: queued_repair_time_seconds_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."QUEUED_REPAIR_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
  }

  measure: queued_repair_time_minutes_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."QUEUED_REPAIR_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: queued_repair_time_hours_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."QUEUED_REPAIR_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
    value_format_name: decimal_1
  }


  measure: cost_per_invocation {
    group_label: "Snowflake Costs"
    type: number
    sql: 1.0 * ${compute_cost} / nullif(${num_invocations}, 0) ;;
    value_format_name: usd
  }

  measure: cost_per_model_execution {
    group_label: "Snowflake Costs"
    type: number
    sql: 1.0 * ${compute_cost} / nullif(${num_model_executions}, 0) ;;
    value_format: "$0.0000"
  }

}
