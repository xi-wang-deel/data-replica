include: "../base/data_changes_management_logs.view.lkml"
view: +data_changes_management_logs {

  dimension_group: time_to_last_checked {
    type: duration
    sql_start: ${created_raw} ;;
    sql_end: ${last_checked_raw} ;;
    description: "Duration between the change log was created and was lastly marked as checked"
  }

  measure: average_days_to_last_checked {
    type: average
    sql: ${days_time_to_last_checked};;
    value_format: "0.00"
    description: "average days between the change log was created and was lastly marked as checked"
  }

  measure: count_employees {
    type: count_distinct
    description: "Count of employees with data changes"
    sql: ${employee_contract_oid} ;;
  }

  measure: count_data_changes_api {
    type: count
    description: "The total of data changes using API"
    filters: [is_integrated_api: "yes"]
  }

  measure: count_employee_data_changes_api {
    type: count_distinct
    description: "The total of employees with data changed using API"
    sql: ${employee_contract_oid} ;;
    filters: [is_integrated_api: "yes"]
  }

  measure: max_created_date {
    type: date
    description: "Last data change created"
    sql: max(${TABLE}.created_at) ;;
  }

  measure: min_created_date {
    type: date
    description: "First data change created"
    sql: min(${TABLE}.created_at) ;;
  }

}
