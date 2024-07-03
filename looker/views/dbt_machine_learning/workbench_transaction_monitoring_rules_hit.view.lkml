# This view separates Transaction Monitoring rule names that have been hit using line-change to new rows.
view: workbench_transaction_monitoring_rules_hit {
  derived_table: {
    sql:
      with split_values as (
        select
          cf.custom_value_id,
          cf.task_id,
          split(cf.custom_value, '\n') as values_array,
          cf2.custom_value as type_of_review,
          tas.created_at,
          tas.completed_at
        from
            -- if dev -- dev_analytics.dbt_deel_ops_workbench.fact_ops_workbench_custom_fields as cf
            -- if prod -- analytics.dbt_deel_ops_workbench.fact_ops_workbench_custom_fields as cf
        left join
            -- if dev -- dev_analytics.dbt_deel_ops_workbench.fact_ops_workbench_custom_fields as cf2
            -- if prod -- analytics.dbt_deel_ops_workbench.fact_ops_workbench_custom_fields as cf2
        on cf.task_id = cf2.task_id
        left join
            -- if dev -- dev_analytics.dbt_deel_ops_workbench.fact_ops_workbench_tasks as tas
            -- if prod -- analytics.dbt_deel_ops_workbench.fact_ops_workbench_tasks as tas
        on cf.task_id = tas.task_id
        where cf.custom_field_configuration_id = 'e10e5431-6abd-4bd0-928e-27ef1a982ed2'
          and cf2.custom_field_configuration_id = 'fa533c64-b25f-4adf-8407-89dbf0888f4a'
      ),
      flattened_values as (
        select
          custom_value_id,
          task_id,
          value::string as rule,
          type_of_review,
          created_at,
          completed_at
        from split_values,
        lateral flatten(input => values_array) as f
      )
      select * from flattened_values
      ;;
  }

  dimension: custom_field_configuration_id {
    description: "The ID of the custom field"
    type: string
    sql: ${TABLE}.custom_value_id ;;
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

  dimension: type_of_review {
    description: "The type of the review (Withdrawal / Payment)"
    type: string
    sql: ${TABLE}.type_of_review ;;
  }

  dimension: created_at {
    description: "The date the task was created"
    type: date_time
    sql: ${TABLE}.created_at ;;
  }

  dimension: completed_at {
    description: "The date the task was completed"
    type: date_time
    sql: ${TABLE}.completed_at ;;
  }

  measure: count {
    type: count
  }
}
