view: rpt_pcc_by_payroll_cycle {
  label: "rpt_pcc_by_payroll_cycle"
  sql_table_name:
    -- if dev -- dev_analytics.rpt_payroll.rpt_pcc_by_payroll_cycle
    -- if prod -- analytics.rpt_payroll.rpt_pcc_by_payroll_cycle
    ;;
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
      dim_legal_entity.legal_entity_id,
      dim_legal_entity.legal_entity_name,
      dim_country.country,
      fact_payroll_cycles.cycle_type,
      fact_payroll_cycles.payroll_event_type,
      fact_payroll_cycles.payroll_cycle_reference,
      cycle_start_date,
      cycle_end_date,
      days_client_submission_to_upload_g2n,
      days_icp_g2n_to_upload_payslips,
      days_upload_payslips_to_publish_payroll,
      days_published_package_to_generate_payout,
      days_generate_payout_to_publish_payslip,
      days_to_process_payroll_cycles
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
    description: "The number of days from client submission task complete to publish payslips task complete"
  }

  dimension: days_client_submission_to_upload_g2n {
    type: number
    sql: ${TABLE}.days_to_upload_g2n ;;
    description: "The number of days from client submission to ICP G2N uploaded"
  }

  dimension: days_icp_g2n_to_upload_payslips {
    type: number
    sql: ${TABLE}.days_icp_g2n_to_upload_payslips ;;
    description: "The number of days from ICP G2N uploaded to upload payslip"
  }

  dimension: days_upload_payslips_to_publish_payroll {
    type: number
    sql: ${TABLE}.days_upload_payslips_to_published_package ;;
    description: "The number of days from upload payslip to PRM published payroll packages"
  }

  dimension: days_client_submission_to_publish_payroll {
    type: number
    sql: ${TABLE}.days_to_publish_payroll_packages ;;
    description: "The number of days from upload payslip to PRM published payroll packages"
  }

  dimension: days_publish_payroll_to_approve_packages {
    type: number
    sql: ${TABLE}.days_to_approve_payroll_packages ;;
    description: "The number of days from PRM published payroll packages to client reviewed payroll packages"
  }

  dimension: days_published_package_to_generate_payout {
    type: number
    sql: ${TABLE}.days_published_package_to_generate_payout ;;
    description: "The number of days from PRM published payroll packages to PRM generate payout"
  }

  dimension: days_generate_payout_to_publish_payslip {
    type: number
    sql: ${TABLE}.days_generate_payout_to_publish_payslip ;;
    description: "The number of days from PRM generate payout to publish payslips"
  }

  dimension: days_published_payroll_to_publish_payslip {
    type: number
    sql: ${TABLE}.days_published_package_to_publish_payslip;;
    description: "The number of days from PRM published payroll packages to publish payslips"
  }

  dimension: count_tasks_completed_filtered {
    type: number
    sql: ${TABLE}.count_tasks_completed_filtered ;;
    description: "Count completed tasks of the payroll cycle with a filter applied (filtered tasks: 1, 2, 3, 4, 11, 20, 31, 32, 33, 34, 35, 36)"
  }

  dimension: count_total_tasks_filtered {
    type: number
    sql: ${TABLE}.count_total_tasks_filtered ;;
    description: "Count total tasks of the payroll cycle with a filter applied (filtered tasks: 1, 2, 3, 4, 11, 20, 31, 32, 33, 34, 35, 36)"
  }

  dimension: task_completion_filtered {
    type: number
    sql: ${TABLE}.task_completion_filtered ;;
    description: "The rate of tasks completion for that cycle, filtering out tasks: 1, 2, 3, 4, 11, 20, 31, 32, 33, 34, 35, 36."
  }

  dimension: cycle_completed_filtered {
    type: yesno
    sql: ${TABLE}.cycle_completed_filtered ;;
    description: "Boolean indicates whether this cycle was completed - only considering a set of tasks (filtered tasks: 1, 2, 3, 4, 11, 20, 31, 32, 33, 34, 35, 36)"
  }

  dimension: cycle_overdue {
    type: yesno
    sql: ${TABLE}.cycle_overdue ;;
    description: "Boolean indicates whether the cycle is overdue"
  }

  dimension: client_submission_completed {
    type: yesno
    sql: ${TABLE}.client_submission_completed ;;
    description: "Boolean field indicates whether the milestone task 5 - client submission was completed"
  }

  dimension: publish_payroll_package_completed {
    type: yesno
    sql: ${TABLE}.publish_payroll_package_completed ;;
    description: "Boolean field indicates whether the milestone task 19 - publish payroll package for client review was completed"
  }

  dimension: publish_payslip_completed {
    type: yesno
    sql: ${TABLE}.publish_payslip_completed ;;
    description: "Boolean field indicates whether the milestone task 27 - publish payslips to employees was completed"
  }

  dimension: review_payroll_package_completed {
    type: yesno
    sql: ${TABLE}.review_payroll_package_completed ;;
    description: "Boolean field indicates whether the milestone task 29 - client review payroll package was completed"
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

  measure: avg_days_to_process_payroll_cycles {
    type: average
    sql: ${TABLE}.days_to_process_payroll_cycles ;;
    value_format: "#.00;(#.00)"
    drill_fields: [detail*]
    description: "The average number of days from client submission task complete to publish payslips task complete"
  }

  measure: days_to_upload_g2n {
    type: average
    group_label: "Avg Days to Process Cycle Stages"
    sql: ${TABLE}.days_to_upload_g2n ;;
    value_format: "#.00;(#.00)"
    drill_fields: [detail*]
    description: "Days from client submission to ICP G2N uploaded"
  }

  measure: days_to_publish_payroll_packages {
    type: average
    group_label: "Avg Days to Process Cycle Stages"
    sql: ${TABLE}.days_to_publish_payroll_packages ;;
    value_format: "#.00;(#.00)"
    drill_fields: [detail*]
    description: "Days from client submission to PRM published payroll packages"
  }

  measure: days_to_approve_payroll_packages {
    type: average
    group_label: "Avg Days to Process Cycle Stages"
    sql: ${TABLE}.days_to_approve_payroll_packages ;;
    value_format: "#.00;(#.00)"
    drill_fields: [detail*]
    description: "Days from PRM published payroll packages to client reviewed payroll packages"
  }

  measure: avg_days_icp_g2n_to_upload_payslips {
    type: average
    group_label: "Avg Days to Process Cycle Stages"
    sql: ${TABLE}.days_icp_g2n_to_upload_payslips ;;
    value_format: "#.00;(#.00)"
    drill_fields: [detail*]
    description: "The average number of days from ICP G2N uploaded to upload payslip."
  }

  measure: avg_days_upload_payslips_to_publish_package {
    type: average
    group_label: "Avg Days to Process Cycle Stages"
    sql: ${TABLE}.days_upload_payslips_to_published_package ;;
    value_format: "#.00;(#.00)"
    drill_fields: [detail*]
    description: "The average number of days from upload payslip to PRM published payroll packages"
  }

  measure: avg_days_published_package_to_generate_payout {
    type: average
    group_label: "Avg Days to Process Cycle Stages"
    sql: ${TABLE}.days_published_package_to_generate_payout ;;
    value_format: "#.00;(#.00)"
    drill_fields: [detail*]
    description: "The average number of days from PRM published payroll packages to PRM generate payout"
  }

  measure: avg_days_generate_payout_to_publish_payslip {
    type: average
    group_label: "Avg Days to Process Cycle Stages"
    sql: ${TABLE}.days_generate_payout_to_publish_payslip ;;
    value_format: "#.00;(#.00)"
    drill_fields: [detail*]
    description: "The average number of days from PRM generate payout to publish payslips"
  }

  measure: avg_days_published_package_to_publish_payslip {
    type: average
    group_label: "Avg Days to Process Cycle Stages"
    sql: ${TABLE}.days_published_package_to_publish_payslip ;;
    value_format: "#.00;(#.00)"
    drill_fields: [detail*]
    description: "The average number of days from PRM published payroll packages to publish payslips"
  }

  measure: count_overdue_cycles {
    type: count_distinct
    sql: ${payroll_event_id} ;;
    filters: [cycle_overdue: "yes"]
    description: "Count of cycles that have at least one overdue task"
    drill_fields: [
      dim_legal_entity.legal_entity_id,
      dim_legal_entity.legal_entity_name,
      payroll_event_id,
      cycle_start_date,
      cycle_end_date,
      dim_country.country,
      fact_payroll_cycles.cycle_type,
      fact_payroll_cycles.payroll_event_type,
]
  }



#}

}
