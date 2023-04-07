include: "/looker/views/dbt_product/core_payroll/base/data_changes_management_logs.view.lkml"
view: +data_changes_management_logs {

  dimension_group: time_to_last_checked {
    type: duration
    sql_start: ${created_raw} ;;
    sql_end: ${last_checked_raw} ;;
    description: "duration between the change log was created and was lastly marked as checked"
  }

  measure: average_days_to_last_checked {
    type: average
    sql: ${days_time_to_last_checked};;
    value_format: "0.00"
    description: "average days between the change log was created and was lastly marked as checked"
  }
}
