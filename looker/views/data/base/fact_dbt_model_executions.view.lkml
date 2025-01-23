view: fact_dbt_model_executions {
  sql_table_name:
    -- if dev -- dev_analytics.data_internal.fact_dbt_model_executions
    -- if prod -- analytics.data_internal.fact_dbt_model_executions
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
    description: "The folder where model lives"
    type: string
    sql: ${TABLE}."FOLDER" ;;
  }

  dimension: invocation_id {
    description: "Unique identifier of a dbt invocation (when dbt run / build is invoked in production)"
    type: string
    sql: ${TABLE}."INVOCATION_ID" ;;
  }

  dimension: materialization {
    description: "incremental / table / view / snapshot / test (the last two not really materializations, which only applies to models)"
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
    drill_fields: [drill_set*]
  }

  dimension: group_name {
    description: "The group assigned to the node through dbt groups"
    type: string
    sql: ${TABLE}.group_name ;;
  }

  dimension: dashboard_link {
    type: string
    sql: 'https://deel.cloud.looker.com/dashboards/1526?Dbt+Run+Started+Date=30+day&Model=' || ${model}  ;;
  }

  dimension_group: query_completed {
    description: "The time when the query was completed on Snowflake"
    type: time
    timeframes: [
      raw,
      hour,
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
    description: "The time when the query started on Snowflake"
    type: time
    timeframes: [
      raw,
      hour,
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
    sql: lower(${TABLE}."SCHEMA") ;;
    link: {
      label: "Schema Deep-Dive"
      url: "https://deel.cloud.looker.com/dashboards/1526?Dbt+Run+Started+Date={{ _filters['fact_dbt_model_executions.dbt_run_started_date'] | url_encode }}&Breakdown+Parameter={{ _filters['fact_dbt_model_executions.breakdown_parameter'] | url_encode }}&Resource+Type={{ _filters['fact_dbt_model_executions.resource_type'] | url_encode }}&Schema={{ value }}"
    }
  }

  dimension: tags {
    description: "The complete list of tags as an array (so sub-string filtering doesn't work :( )"
    type: string
    sql: ${TABLE}."TAGS" ;;
  }

  dimension: snowflake_query_id {
    description: "The query ID of the longest taking SELECT / CREATE TABLE AS SELECT / CREATE VIEW query"
    type: string
    sql: ${TABLE}."SNOWFLAKE_QUERY_ID" ;;
    link: {
      label: "Query Profile"
      url: "https://app.snowflake.com/eu-west-1/dd28057/#/compute/history/queries/{{ value }}/profile"
    }
  }

  dimension: frequency {
    description: "How often the model runs, based on a hardcoded list of tags used in Airflow. Possible values are Daily, Hourly, Hourly++ (the model runs in Airflow more than 24 times per day)"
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
    description: "The warehouse used for executing the model. For now limited to TRANSFORMING & PUBLIC"
    type: string
    sql: ${TABLE}."WAREHOUSE_NAME" ;;
  }

  dimension: resource_type {
    description: "model/test/snapshot"
    type: string
    sql: ${TABLE}."RESOURCE_TYPE" ;;
  }

  dimension: depends_on_nodes {
    description: "An array of the nodes the model depends on (ie models ref'd directly from the model). Note: only goes on layer upstream, not recursive"
    type: string
    sql: ${TABLE}."DEPENDS_ON_NODES" ;;
  }

  dimension: warehouse_size {
    description: "The size of the warehouse used for the execution (X-Small / Medium / Large / X-Large / 2X Large)"
    type: string
    sql: ${TABLE}."WAREHOUSE_SIZE" ;;
  }

  parameter: breakdown_parameter {
    description: "The value for the the chosen breakdown (ie, if you pick 'model', then this field would contain the name of each model)"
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
    allowed_value: {
      value: "Model"
    }
    allowed_value: {
      value: "Schema"
    }
  }

  dimension: breakdown {
    description: "Dynamic entity for using on dashboard filters"
    type: string
    sql: case when {% parameter breakdown_parameter %} = 'Frequency' then ${frequency}
      when {% parameter breakdown_parameter %} = 'Warehouse Size' then ${warehouse_size}
      when {% parameter breakdown_parameter %} = 'Database' then ${database}
      when {% parameter breakdown_parameter %} = 'Materialization' then ${materialization}
      when {% parameter breakdown_parameter %} = 'Resource Type' then ${resource_type}
      when {% parameter breakdown_parameter %} = 'Model' then ${model}
      when {% parameter breakdown_parameter %} = 'Schema' then ${schema}
      when {% parameter breakdown_parameter %} = 'No Breakdown' then null
      end
    ;;
  }

  # Measures

  measure: num_model_executions {
    description: "The number of models x executions"
    type: count
    drill_fields: [warehouse_name]
  }

  measure: num_invocations {
    description: "Number of dbt runs; technically distinct invocation_ids"
    type: count_distinct
    sql: ${invocation_id} ;;
  }

  measure: num_models {
    type: count_distinct
    sql: ${model} ;;
  }

  # measure: dynamic_runtime {
  #   type: number
  #   sql: case when {% condition fact_dbt_model_executions.model %} '' {% endcondition %} then ${total_runtime_hours_snowflake}
  #   else ${total_runtime_seconds_snowflake} end ;;
  # }

  measure: total_runtime_seconds_dbt {
    group_label: "Query Timing"
    description: "The total runtime in dbt (typically higher than Snowflake query time due to delays in dbt starting the jobs)"
    type: sum
    sql: ${TABLE}."TOTAL_RUN_TIME_SECONDS_DBT" ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: total_runtime_seconds_snowflake {
    group_label: "Query Timing"
    type: sum
    sql: ${TABLE}."TOTAL_RUN_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: avg_runtime_dbt_secs {
    group_label: "Query Timing"
    description: "The average number of seconds each dbt invocation took"
    type: number
    sql: 1.0 * ${total_runtime_seconds_dbt} / nullif(${num_invocations}, 0) ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: avg_runtime_dbt_mins {
    group_label: "Query Timing"
    description: "The average number of seconds each dbt invocation took"
    type: number
    sql: ${avg_runtime_dbt_secs} / 60.0 ;;
    value_format_name: decimal_2
    drill_fields: [drill_set*]
  }

  measure: total_runtime_minutes_dbt {
    group_label: "Query Timing"
    type: number
    sql: ${total_runtime_seconds_dbt} / 60.0 ;;
    value_format_name: decimal_2
    drill_fields: [drill_set*]
  }

  measure: total_runtime_minures_snowflake {
    group_label: "Query Timing"
    type: number
    sql: ${total_runtime_seconds_snowflake} / 60.0 ;;
    value_format_name: decimal_2
    drill_fields: [drill_set*]
  }

  measure: total_runtime_hours_dbt {
    group_label: "Query Timing"
    type: number
    sql: ${total_runtime_seconds_dbt} / 60.0 / 60.0 ;;
    value_format_name: decimal_2
    drill_fields: [drill_set*]
  }

  measure: total_runtime_hours_snowflake {
    group_label: "Query Timing"
    type: number
    sql: ${total_runtime_seconds_snowflake} / 60.0 / 60.0 ;;
    drill_fields: [drill_set*]
    value_format_name: decimal_2
  }

  measure: avg_runtime_per_model_snowflake_secs {
    group_label: "Query Timing"
    description: "The average number of seconds each model took to run on Snowflake"
    type: number
    sql: 1.0 * ${total_runtime_seconds_snowflake} / (nullif(${num_models} * ${num_invocations}, 0)) ;;
    value_format_name: decimal_2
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
    description: "Estimated compute cost: https://docs.snowflake.com/en/user-guide/cost-understanding-compute, from dbt_snowflake_monitoring"
    group_label: "Snowflake Costs"
    type: sum
    sql: ${TABLE}."COMPUTE_COST" ;;
    value_format_name: usd
    drill_fields: [drill_set*]
  }

  measure: cloud_services_cost {
    description: "Estimated cloud services cost, from dbt_snowflake_monitoring"
    group_label: "Snowflake Costs"
    type: sum
    sql: ${TABLE}."CLOUD_SERVICES_COST" ;;
    value_format_name: usd
    drill_fields: [drill_set*]
  }

  measure: total_cost {
    description: "Compute + Cloud Services cost"
    group_label: "Snowflake Costs"
    type: number
    sql: ${compute_cost} + ${cloud_services_cost} ;;
    value_format_name: usd
    drill_fields: [drill_set*]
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
    description: "The number of seconds the query took to compile on Snowflake"
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."COMPILATION_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
  }

  measure: compilation_time_minutes_snowflake {
    description: "The number of minutes the query took to compile on Snowflake"
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."COMPILATION_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: compilation_time_hours_snowflake {
    description: "The number of hours the query took to compile on Snowflake"
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."COMPILATION_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
      # case when {% condition fact_dbt_model_executions.model %} '' {% endcondition %} then 1
      # else 4 end) ;;
    # value_format_name: decimal_1
  }

  measure: execution_time_seconds_snowflake {
    description: "The number of seconds the query took to execute on Snowflake"
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."EXECUTION_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
    drill_fields: [drill_set*]
  }

  measure: avg_execution_time_seconds_snowflake {
    description: "The number of seconds the query took to execute on Snowflake"
    group_label: "Query Timing - Detailed"
    type: average
    sql: ${TABLE}."EXECUTION_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
    drill_fields: [drill_set*]
  }


  measure: execution_time_minutes_snowflake {
    description: "The number of minutes the query took to execute on Snowflake"
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."EXECUTION_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: execution_time_hours_snowflake {
    description: "The number of hours the query took to execute on Snowflake"
    group_label: "Query Timing - Detailed"
    type: sum
    sql: --round(
      ${TABLE}."EXECUTION_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
      # case when {% condition fact_dbt_model_executions.model %} '' {% endcondition %} then 1
      # else 4 end)  ;;
    value_format_name: decimal_2
    drill_fields: [drill_set*]
  }


  measure: queued_overload_time_seconds_snowflake {
    description: "The number of seconds the query spent in overload status on Snowflake, due to the cluster being unavailable"
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."QUEUED_OVERLOAD_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
  }

  measure: queued_overload_time_minutes_snowflake {
    description: "The number of minutes the query spent in overload status on Snowflake, due to the cluster being unavailable"
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."QUEUED_OVERLOAD_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: queued_overload_time_hours_snowflake {
    description: "The number of hours the query spent in overload status on Snowflake, due to the cluster being unavailable"
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."QUEUED_OVERLOAD_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
      # case when {% condition fact_dbt_model_executions.model %} '' {% endcondition %} then 1
      # else 4 end) ;;
    value_format_name: decimal_2
  }

  measure: queued_provisioning_time_seconds_snowflake {
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."QUEUED_PROVISIONING_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
  }

  measure: queued_provisioning_time_minutes_snowflake {
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."QUEUED_PROVISIONING_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: queued_provisioning_time_hours_snowflake {
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."QUEUED_PROVISIONING_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: queued_repair_time_seconds_snowflake {
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."QUEUED_REPAIR_TIME_SECONDS_SNOWFLAKE" ;;
    value_format_name: decimal_0
  }

  measure: queued_repair_time_minutes_snowflake {
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."QUEUED_REPAIR_TIME_SECONDS_SNOWFLAKE" / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: queued_repair_time_hours_snowflake {
    group_label: "Query Timing - Detailed"
    type: sum
    sql: ${TABLE}."QUEUED_REPAIR_TIME_SECONDS_SNOWFLAKE" / 60.0 / 60.0 ;;
    value_format_name: decimal_1
  }

  measure: cost_per_invocation {
    group_label: "Snowflake Costs"
    type: number
    sql: 1.0 * ${total_cost} / nullif(${num_invocations}, 0) ;;
    value_format_name: usd
  }

  measure: cost_per_model_execution {
    group_label: "Snowflake Costs"
    type: number
    sql: 1.0 * ${total_cost} / nullif(${num_model_executions}, 0) ;;
    value_format: "$0.0000"
  }

  set: drill_set {
    fields: [
      snowflake_query_id,
      schema,
      model,
      group_name,
      query_started_time,
      query_completed_time,
      compute_cost,
      cloud_services_cost
    ]
  }

}
