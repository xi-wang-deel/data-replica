view: rpt_pcc_by_payroll_cycle {
  label: "rpt_pcc_by_payroll_cycle"
  sql_table_name: dbt_payroll.rpt_pcc_by_payroll_cycle ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:01/09/2024;;
## Updated date:01/09/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll event id"
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_start ;;
    description: "Payroll cycle start date"
  }

  dimension_group: cycle_end {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_end ;;
    description: "Payroll cycle end date"
  }

  dimension: cycle_completed {
    type: yesno
    sql: ${TABLE}.cycle_completed ;;
    description: "Boolean field indicates whether the cycle has all tasks completed"
  }

  dimension: cycle_completed_ontime {
    type: yesno
    sql: ${TABLE}.cycle_completed_ontime ;;
    description: "Boolean field indicates whether cycle is completed with all tasks completed ontime"
  }

  dimension: payment_released_ontime {
    type: yesno
    sql: ${TABLE}.payment_released_ontime ;;
    description: "Boolean field indicates whether the payment released was before or on due date"
  }

  dimension: days_to_process_payroll_cycles {
    type: number
    sql: ${TABLE}.days_to_process_payroll_cycles ;;
    description: "The number of days from client submission task complete to payment released task complete"
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
    description: "Count payroll cycles"
  }

  measure: count_tasks_completed {
    type: average
    sql: ${TABLE}.count_tasks_completed ;;
    value_format: "#.00;(#.00)"
    description: "Count of all tasks that are marked as completed"
  }

  measure: count_total_tasks {
    type: average
    sql: ${TABLE}.count_total_tasks ;;
    value_format: "#.00;(#.00)"
    description: "Count of all tasks that are applicable"
  }

  measure: count_tasks_completed_ontime {
    type: average
    sql: ${TABLE}.count_tasks_completed_ontime ;;
    value_format: "#.00;(#.00)"
    description: "Count of all tasks that are marked as completed before the due date"
  }

  measure: tasks_completion_rate {
    type: average
    sql: ${TABLE}.tasks_completion_rate ;;
    value_format: "#.00;(#.00)"
    description: "Tasks completion rate overall"
  }

  measure: tasks_completion_ontime_rate {
    type: average
    sql: ${TABLE}.tasks_completion_ontime_rate ;;
    value_format: "#.00;(#.00)"
    description: "Tasks completion ontime rate: number of tasks completed ontime/ total tasks"
  }

  measure: days_to_upload_g2n {
    type: average
    sql: ${TABLE}.days_to_upload_g2n ;;
    value_format: "#.00;(#.00)"
    description: "Days from client submission to ICP G2N uploaded"
  }

  measure: days_to_publish_payroll_packages {
    type: average
    sql: ${TABLE}.days_to_publish_payroll_packages ;;
    value_format: "#.00;(#.00)"
    description: "Days from client submission to PRM published payroll packages"
  }

  measure: days_to_approve_payroll_packages {
    type: average
    sql: ${TABLE}.days_to_approve_payroll_packages ;;
    value_format: "#.00;(#.00)"
    description: "Days from PRM published payroll packages to client reviewed payroll packages"
  }


#}

}
