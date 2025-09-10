view: fact_daily_workers {
  sql_table_name: 
   -- if dev -- dev_people_analytics.information_mart.fact_daily_workers
   -- if prod -- people_analytics.information_mart.fact_daily_workers
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:09/05/25;;
## Updated date:09/05/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension_group: calendar {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.calendar_date ;;
    description: "Reference date."
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}.termination_type ;;
    description: "Indicates whether the termination is Voluntary or Involuntary"
  }

  dimension: termination_impact {
    type: string
    sql: ${TABLE}.termination_impact ;;
    description: "Impact of termination, primary values are Regrettable / Non-Regrettable."
  }

  dimension: is_active {
    type: number
    sql: ${TABLE}.is_active ;;
    description: "Indicates if the worker is active on the given calendar date."
  }

  dimension: is_terminated {
    type: number
    sql: ${TABLE}.is_terminated ;;
    description: "Indicates if the worker is terminated on the given calendar date."
  }

  dimension: not_started_yet {
    type: number
    sql: ${TABLE}.not_started_yet ;;
    description: "Indicates if the worker has not started yet on the given calendar date."
  }

  dimension: is_first_day {
    type: number
    sql: ${TABLE}.is_first_day ;;
    description: "Indicates if the given calendar date is the worker's first day."
  }

  dimension: is_termination_day {
    type: number
    sql: ${TABLE}.is_termination_day ;;
    description: "Indicates if the given calendar date is the worker's termination day."
  }

  dimension: was_active_beginning_of_month {
    type: number
    sql: ${TABLE}.was_active_beginning_of_month ;;
    description: "Indicates if the worker was active at the beginning of the month."
  }

  dimension: was_active_beginning_of_quarter {
    type: number
    sql: ${TABLE}.was_active_beginning_of_quarter ;;
    description: "Indicates if the worker was active at the beginning of the quarter."
  }

  dimension: was_active_beginning_of_year {
    type: number
    sql: ${TABLE}.was_active_beginning_of_year ;;
    description: "Indicates if the worker was active at the beginning of the year."
  }

  dimension: was_active_end_of_month {
    type: number
    sql: ${TABLE}.was_active_end_of_month ;;
    description: "Indicates if the worker was active at the end of the month."
  }

  dimension: was_active_end_of_quarter {
    type: number
    sql: ${TABLE}.was_active_end_of_quarter ;;
    description: "Indicates if the worker was active at the end of the quarter."
  }

  dimension: was_active_end_of_year {
    type: number
    sql: ${TABLE}.was_active_end_of_year ;;
    description: "Indicates if the worker was active at the end of the year."
  }

  dimension: was_terminated_this_month {
    type: number
    sql: ${TABLE}.was_terminated_this_month ;;
    description: "Indicates if the worker was terminated during the current month."
  }

  dimension: was_terminated_this_quarter {
    type: number
    sql: ${TABLE}.was_terminated_this_quarter ;;
    description: "Indicates if the worker was terminated during the current quarter."
  }

  dimension: was_terminated_this_year {
    type: number
    sql: ${TABLE}.was_terminated_this_year ;;
    description: "Indicates if the worker was terminated during the current year."
  }

##################
#---MEASURES-----#
##################

  measure: count_total_workers {
    label: "Total Workers (Unique IDs)"
    group_label: "Headcount - Overall"
    type: count_distinct
    sql: ${worker_id} ;;
    description: "The total number of different worker IDs we had in Deel."
  }

  measure: count_current_active_workers {
    label: "Active Workers"
    group_label: "Headcount - Active"
    type: count_distinct
    sql: CASE WHEN ${is_active} = 1 THEN ${worker_id} END ;;
    description: "Count of active workers on the selected date."
  }

  measure: count_all_terminations {
    label: "Terminated Workers (Total)"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${is_terminated} = 1 THEN ${worker_id} END ;;
    description: "Total count of workers terminated historically."
  }

  measure: count_month_terminations {
    label: "Terminated Workers (Month)"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${was_terminated_this_month} = 1 THEN ${worker_id} END ;;
    description: "Count of workers terminated month-to-date."
  }

  measure: count_quarter_terminations {
    label: "Terminated Workers (Quarter)"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${was_terminated_this_quarter} = 1 THEN ${worker_id} END ;;
    description: "Count of workers terminated quarter-to-date."
  }

  measure: count_year_terminations {
    label: "Terminated Workers (Year)"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${was_terminated_this_year} = 1 THEN ${worker_id} END ;;
    description: "Count of workers terminated year-to-date."
  }

  ## --- ACTIVE WORKERS AT PERIOD START ---

  measure: count_active_workers_beginning_of_month {
    label: "Active Workers (BOM)"
    group_label: "Headcount - Active"
    type: count_distinct
    sql: CASE WHEN ${was_active_beginning_of_month} = 1 THEN ${worker_id} END ;;
    description: "Count of workers active at the beginning of the month."
  }

  measure: count_active_workers_beginning_of_quarter {
    label: "Active Workers (BOQ)"
    group_label: "Headcount - Active"
    type: count_distinct
    sql: CASE WHEN ${was_active_beginning_of_quarter} = 1 THEN ${worker_id} END ;;
    description: "Count of workers active at the beginning of the quarter."
  }

  measure: count_active_workers_beginning_of_year {
    label: "Active Workers (BOY)"
    group_label: "Headcount - Active"
    type: count_distinct
    sql: CASE WHEN ${was_active_beginning_of_year} = 1 THEN ${worker_id} END ;;
    description: "Count of workers active at the beginning of the year."
  }

  measure: count_active_workers_end_of_month {
    label: "Active Workers (EOM)"
    group_label: "Headcount - Active"
    type: count_distinct
    sql: CASE WHEN ${was_active_end_of_month} = 1 THEN ${worker_id} END ;;
    description: "Count of workers active at the beginning of the month."
  }

  measure: count_active_workers_end_of_quarter {
    label: "Active Workers (EOQ)"
    group_label: "Headcount - Active"
    type: count_distinct
    sql: CASE WHEN ${was_active_end_of_quarter} = 1 THEN ${worker_id} END ;;
    description: "Count of workers active at the beginning of the quarter"
  }

  measure: count_active_workers_end_of_year {
    label: "Active Workers (EOY)"
    group_label: "Headcount - Active"
    type: count_distinct
    sql: CASE WHEN ${was_active_end_of_year} = 1 THEN ${worker_id} END ;;
    description: "Count of workers active at the beginning of the year."
  }

  measure: count_voluntary_terminations {
    label: "Voluntary Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${termination_type} = 'Voluntary' AND ${was_terminated_this_month} = 1 THEN ${worker_id} END ;;
    description: "Count of voluntary terminations."
  }

  measure: count_involuntary_terminations {
    label: "Involuntary Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${termination_type} = 'Involuntary' AND ${was_terminated_this_month} = 1 THEN ${worker_id} END ;;
    description: "Count of involuntary terminations."
  }

  measure: count_regrettable_terminations {
    label: "Regrettable Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${termination_impact} = 'Regrettable' AND ${was_terminated_this_month} = 1 THEN ${worker_id} END ;;
    description: "Count of regrettable terminations."
  }

  measure: count_non_regrettable_terminations {
    label: "Non-Regrettable Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${termination_impact} = 'Non-regrettable' AND ${was_terminated_this_month} = 1 THEN ${worker_id} END ;;
    description: "Count of non-regrettable terminations."
  }

  measure: count_voluntary_regrettable_terminations {
    label: "Voluntary Regrettable Terminations"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${termination_type} = 'Voluntary' AND ${termination_impact} = 'Regrettable' AND ${was_terminated_this_month} = 1 THEN ${worker_id} END ;;
    description: "Count of voluntary and regrettable terminations."
  }

#}

}
