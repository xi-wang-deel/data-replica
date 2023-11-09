include: "/looker/views/dbt_success/base/gainsight_success_plan.view.lkml"

view: +gainsight_success_plan {

  measure: sum_objective_closed_won {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.closed_won_objective_count ;;
    drill_fields: [detail*]
    description: "Sum of objectives of status Closed Won in a success plan"
  }

  measure: sum_objective_open {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.open_objective_count ;;
    drill_fields: [detail*]
    description: "Sum of objectives currently in an ‘Open’ state in a success plan"
  }

  measure: sum_objective_closed_lost {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.closed_lost_objective_count ;;
    drill_fields: [detail*]
    description: "Sum of objectives of status Closed Lost in a success plan"
  }

  measure: sum_task_open {
    group_label: "Task Measures"
    type: sum
    sql: ${TABLE}.open_task_count ;;
    drill_fields: [detail*]
    description: "Sum of Tasks currently in an ‘Open’ state in a success plan (Open tasks from all objectives in a success plan)."
  }

  measure: sum_objective_total {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.total_objective_count ;;
    drill_fields: [detail*]
    description: "The total number of objectives in a success plan (Open Objective count + Closed Lost Objective Count + Closed Won Objective Count)."
  }

  measure: sum_task_closed {
    group_label: "Task Measures"
    type: sum
    sql: ${TABLE}.closed_task_count ;;
    drill_fields: [detail*]
    description: "Sum of Tasks that are closed in a success plan (Closed tasks from all objectives in a success plan)"
  }

}
