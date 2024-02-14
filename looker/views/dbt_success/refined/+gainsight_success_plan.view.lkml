include: "/looker/views/dbt_success/base/gainsight_success_plan.view.lkml"

view: +gainsight_success_plan {

  dimension: is_onboarding_delayed {
    group_label: "SP Onboarding Dimensions"
    type: yesno
    sql: ${TABLE}.actual_go_live_date > ${TABLE}.planned_go_live_date;;
    description: "Returns TRUE when actual_go_live_date is after planned_go_live_date"
  }

  dimension: days_onboarding_delay_diff {
    group_label: "SP Onboarding Dimensions"
    type: duration_day
    sql_start:  ${TABLE}.planned_go_live_date ;;
    sql_end: ${TABLE}.actual_go_live_date;;
    description: "Number of day between actual_go_live_date and planned_go_live_date (+/-)"
    hidden: yes
  }

  dimension: days_onboarding_delay {
    group_label: "SP Onboarding Dimensions"
    type: number
    sql: case when ${days_onboarding_delay_diff} > 0 then ${days_onboarding_delay_diff} else 0 end ;;
    description: "Number of day between actual_go_live_date and planned_go_live_date"
  }

  measure: sum_objective_closed_won {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.objective_closed_won ;;
    drill_fields: [detail*]
    description: "Sum of objectives of status Closed Won in a success plan"
  }

  measure: sum_objective_open {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.objective_open ;;
    drill_fields: [detail*]
    description: "Sum of objectives currently in an ‘Open’ state in a success plan"
  }

  measure: sum_objective_closed_lost {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.objective_closed_lost ;;
    drill_fields: [detail*]
    description: "Sum of objectives of status Closed Lost in a success plan"
  }

  measure: sum_task_open {
    group_label: "Task Measures"
    type: sum
    sql: ${TABLE}.task_open ;;
    drill_fields: [detail*]
    description: "Sum of Tasks currently in an ‘Open’ state in a success plan (Open tasks from all objectives in a success plan)."
  }

  measure: sum_objective_total {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.objective_total ;;
    drill_fields: [detail*]
    description: "The total number of objectives in a success plan (Open Objective count + Closed Lost Objective Count + Closed Won Objective Count)."
  }

  measure: sum_task_closed {
    group_label: "Task Measures"
    type: sum
    sql: ${TABLE}.task_closed ;;
    drill_fields: [detail*]
    description: "Sum of Tasks that are closed in a success plan (Closed tasks from all objectives in a success plan)"
  }

  measure: sum_employees_onboarded_gp {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.employees_onboarded_gp ;;
    description: "Sum of GP employees onboarded"
  }

  measure: sum_employees_onboarded_eor {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.employees_onboarded_eor ;;
    description: "Number of EOR employees onboarded"
  }

  measure: sum_employees_onboarded_hris {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.employees_onboarded_hris ;;
    description: "Number of HRIS direct workers onboarded"
  }

  measure: sum_employees_onboarded_ics {
    label: "Sum Employees Onboarded Ic"
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.employees_onboarded_ic ;;
    description: "Number of ICs onboarded"
  }

  measure: sum_employees_onboarded_shield {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.employees_onboarded_shield ;;
    description: "Number of Shields onboarded"
  }

  measure: sum_employees_onboarded_usp {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.employees_onboarded_usp ;;
    description: "Number of USPs onboarded"
  }

  measure: sum_employees_onboarded_peo {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.employees_onboarded_peo ;;
    description: "Number of PEOs onboarded"
  }
}
