# This view separates Transaction Monitoring rule names that have been hit using line-change to new rows.
view: workbench_transaction_monitoring_rules_hit {
  derived_table: {
    sql:
      with split_values as (
        select
          custom_value_id,
          task_id,
          split(custom_value, '\n') as values_array
        from
          -- if dev -- dev_analytics.dbt_deel_ops_workbench.fact_ops_workbench_custom_fields
          -- if prod -- analytics.dbt_deel_ops_workbench.fact_ops_workbench_custom_fields
        where custom_field_configuration_id = 'e10e5431-6abd-4bd0-928e-27ef1a982ed2'
      ),
      flattened_values as (
        select
          custom_value_id,
          task_id,
          value::string as rule
        from split_values,
        lateral flatten(input => values_array) as f
      )
      select * from flattened_values
      ;;
  }

  dimension: custom_field_configuration_id {
    description: "The ID of the custom field"
    type: string
    sql: ${TABLE}.custom_field_configuration_id ;;
  }

  dimension: task_id {
    description: "The task ID"
    type: string
    sql: ${TABLE}.task_id ;;
  }

  dimension: rule {
    description: "The rule that has been hit during the Transaction Monitoring flow"
    type: string
    sql: ${TABLE}.rule ;;
  }
}
