include: "/looker/views/dbt_admin/base/airflow_runs_daily.view.lkml"

view: +airflow_runs_daily {

##################
#----AIRFLOW DAG MEASURES----#
##################

#{

  measure: count_runs {
    type: sum
    sql: ${runs}  ;;
    drill_fields: [detail*, count_runs]
  }

  measure: count_runs_success {
    type: sum
    sql: ${runs_success} ;;
    drill_fields: [detail*, count_runs_success]
  }


  measure: count_runs_failed {
    type: sum
    sql: ${runs_failed} ;;
    drill_fields: [detail*, count_runs_failed]
  }

  measure: avg_run_time_success {
    type: average_distinct
    value_format: "0.0"
    sql: ${run_time_mins}  ;;
    drill_fields: [detail*, avg_run_time_success]
  }

  measure: pct_dags_success {
    type: number
    value_format_name: percent_2
    sql: ${count_runs_success} / nullif(${count_runs}, 0) ;;
  }

#}


##################
#----dbt ERROR MEASURES----#
##################

#{

  measure: count_errors {
    type: sum
    sql: ${errors} ;;
    drill_fields: [detail*, count_errors]
  }

  dimension: count_model_errors {
    type: number
    sql: ${model_errors} ;;
    description: ""
    drill_fields: [detail*, count_model_errors]
  }

  dimension: count_test_errors {
    type: number
    sql: ${test_errors} ;;
    drill_fields: [detail*, count_test_errors]
    description: ""
  }

  dimension: count_test_warnings {
    type: number
    sql: ${test_warnings} ;;
    drill_fields: [detail*, count_test_warnings]
    description: ""
  }

  dimension: count_test_failures {
    type: number
    sql: ${test_failures} ;;
    drill_fields: [detail*, count_test_failures]
    description: ""
  }

#}

}
