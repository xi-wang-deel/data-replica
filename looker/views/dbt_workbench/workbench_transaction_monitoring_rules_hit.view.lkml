# This view separates Transaction Monitoring rule names that have been hit using line-change to new rows.
view: workbench_transaction_monitoring_rules_hit {
  derived_table: {
    sql:
      WITH split_values AS (
        SELECT
          id as custom_field_id,
          task_id,
          SPLIT(value, '\n') AS values_array
        FROM RAW.deel_ops_workbench.custom_field_values
        where custom_field_configuration_id = 'e10e5431-6abd-4bd0-928e-27ef1a982ed2'
      ),
      flattened_values AS (
        SELECT
          custom_field_id,
          task_id,
          value::string AS rule
        FROM split_values,
        LATERAL FLATTEN(input => values_array) AS f
      )
      SELECT * FROM flattened_values;
      ;;
  }

  dimension: custom_field_id {
    description: "The ID of the custom field"
    type: number
    sql: ${TABLE}.custom_field_id ;;
  }

  dimension: task_id {
    description: "The task ID"
    type: number
    sql: ${TABLE}.task_id ;;
  }

  dimension: rule {
    description: "The rule that has been hit during the Transaction Monitoring flow"
    type: string
    sql: ${TABLE}.rule ;;
  }
}
