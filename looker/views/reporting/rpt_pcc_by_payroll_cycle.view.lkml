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

  dimension: cycle_completed {
    type: yesno
    sql: ${TABLE}.cycle_completed ;;
    description: "Boolean field indicates whether the cycle has all tasks completed"
  }

  dimension: cycle_auto_completed {
    type: yesno
    sql: ${TABLE}.cycle_auto_completed ;;
    description: "Boolean field indicates whether the cycle has all automated tasks completed"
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

  measure: count_automated_tasks {
    type: average
    sql: ${TABLE}.count_automated_tasks ;;
    value_format: "#.00;(#.00)"
    description: "Count of all tasks that are not manual"
  }

  measure: tasks_completion_rate {
    type: average
    sql: ${TABLE}.tasks_completion_rate ;;
    value_format: "#.00;(#.00)"
    description: "Tasks completion rate overall"
  }

  measure: tasks_auto_completion_rate {
    type: average
    sql: ${TABLE}.tasks_auto_completion_rate ;;
    value_format: "#.00;(#.00)"
    description: "Tasks completion rate, excluding manual tasks"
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
