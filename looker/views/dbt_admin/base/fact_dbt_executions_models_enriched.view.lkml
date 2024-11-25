view: fact_dbt_executions_models_enriched {
  sql_table_name:
   -- if dev -- sand_trevorp_analytics.data_internal.fact_dbt_executions_models_enriched
   -- if prod -- sand_trevorp_analytics.data_internal.fact_dbt_executions_models_enriched
       ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:11/14/24;;
## Updated date:11/14/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: unique_key {
      hidden: yes
      type: string
      sql: ${TABLE}.unique_key ;;
      description: "Unique identifier for a row, this is created by combining invocation_id, node_id, and parent_node_id"
    }

    dimension: dag_id {
      type: string
      sql: ${TABLE}.dag_id ;;
      description: "The Airflow dag name, same value as shown in the Airflow UI."
    }

    dimension: invocation_id {
      type: string
      sql: ${TABLE}.invocation_id ;;
      description: "Identifier for a dbt invocation (when dbt run/dbt build is run as part of an automated transformation task)"
    }

    dimension: node_id {
      type: string
      sql: ${TABLE}.node_id ;;
      description: "Internal identifier for the test, model, or snapshot executed"
    }

    dimension: model {
      group_label: "Node Dimensions"
      type: string
      sql: ${TABLE}.model ;;
      description: "The model value represents the node or parent node of a test executed during an invocation"
    }

    dimension: database {
      group_label: "Node Dimensions"
      type: string
      sql: ${TABLE}.database ;;
      description: "The database from the node executed, or extracted from the parent node"
    }

    dimension: schema {
      group_label: "Node Dimensions"
      type: string
      sql: ${TABLE}.schema ;;
      description: "The schema from the node executed, or extracted from the parent node"
    }

    dimension: group_name {
      group_label: "Node Dimensions"
      type: string
      sql: ${TABLE}.group_name ;;
      description: "The group name from the node executed, or extracted from the parent node"
    }

    dimension: resource_type {
      group_label: "Node Dimensions"
      type: string
      sql: ${TABLE}.resource_type ;;
      description: "The type of node executed (ie. snapshot, model, test)"
    }

    dimension: execution_status {
      group_label: "Node Dimensions"
      type: string
      sql: ${TABLE}.execution_status ;;
      description: "The status of the node execution (ex. pass, fail, skipped)"
    }

    dimension: error_message {
      group_label: "Error Dimensions"
      type: string
      sql: ${TABLE}.error_message ;;
      description: "Error message output recorded for the failing node; this may include error messaging as well as messaging for failing/warning tests"
    }

    dimension: error_result {
      group_label: "Error Dimensions"
      type: number
      sql: ${TABLE}.error_result ;;
      description: "Number of nodes with an error; in the case of a failing/warning test we will record the number of failing records"
    }

    dimension: total_run_time_seconds_dbt {
      group_label: "Node Dimensions"
      type: number
      value_format: "0"
      sql: ${TABLE}.total_run_time_seconds_dbt ;;
      description: "The time the node took to run in dbt, in seconds"
    }

  dimension: total_invocation_run_time_seconds_dbt {
    group_label: "Invocation Dimensions"
    type: number
    value_format: "0"
    sql: ${TABLE}.total_invocation_run_time_seconds_dbt ;;
    description: "The time the invocation took to run in dbt, in seconds. Taking the start and end times of the run to calculate a difference in seconds"
  }

    dimension: is_model_success {
      group_label: "Model Dimensions"
      type: yesno
      sql: ${TABLE}.is_model_success ;;
      description: "Returns TRUE if a model and its child tests have statuses of either 'success', 'pass', or 'warn'"
    }

    dimension: is_invocation_success {
      group_label: "Invocation Dimensions"
      type: yesno
      sql: ${TABLE}.is_invocation_success ;;
      description: "Returns TRUE if all models and tests within an invocation have a status of 'success', 'pass', or 'warn'"
    }

    dimension: has_failing_tests {
      group_label: "Model Dimensions"
      type: yesno
      sql: ${TABLE}.has_failing_tests ;;
      description: "Returns TRUE if a model has a child tests with a status of 'fail'"
    }

    dimension_group: invocation_started {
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
      sql: ${TABLE}.invocation_started_at ;;
      description: "When the dbt run started"
    }

    dimension_group: invocation_completed {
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
      sql: ${TABLE}.invocation_completed_at ;;
      description: "When the dbt run completed"
    }

    dimension_group: model_started {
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
      sql: ${TABLE}.model_started_at ;;
      description: "When the query started on Snowflake"
    }

    dimension_group: model_completed {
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
      sql: ${TABLE}.model_completed_at ;;
      description: "When the query was completed on Snowflake"
    }

    dimension: tags {
      group_label: "Node Dimensions"
      type: string
      sql: ${TABLE}.tags ;;
      description: "List of tags for the model in dbt, eg 'hourly'"
    }

#}

}
