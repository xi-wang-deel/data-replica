include: "/looker/views/dbt_success/base/gainsight_success_plan.view.lkml"

view: +gainsight_success_plan {

# #####################
# MEASURES
# #####################

#{

  measure: sum_days_onboarding_delay {
    group_label: "SP Onboarding Measures"
    type: sum
    sql: ${TABLE}.days_onboarding_delay ;;
    description: "Sum of the number of days between the planned and actual go-live date for a CS Success Plan Onboarding"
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

#}

}
