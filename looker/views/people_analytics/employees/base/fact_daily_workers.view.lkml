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

  dimension: was_terminated_last_12_months {
    type: number
    sql: ${TABLE}.was_terminated_last_12_months ;;
    description: "Indicates if the worker was terminated in the last 12 months."
  }

  dimension: is_active_today {
    type: number
    sql: ${TABLE}.is_active_today ;;
    description: "Indicates if the worker is active on the current date."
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
    sql:
    {% if calendar_date._is_selected %}
      case when ${is_active} = 1 then ${worker_id} end
     {% elsif calendar_month._is_selected %}
       case when ${was_active_end_of_month} = 1 or ${is_active_today} = 1 then ${worker_id} end
     {% elsif calendar_quarter._is_selected %}
       case when ${was_active_end_of_quarter} = 1 or ${is_active_today} = 1 then ${worker_id} end
     {% elsif calendar_year._is_selected %}
       case when ${was_active_end_of_year} = 1 or ${is_active_today} = 1  then ${worker_id} end
    {% else %}
    case when ${is_active_today} = 1 then ${worker_id} end
    {% endif %};;
    description: "Count of active workers (worker ID) on the selected date. If no date was selected, it shows the total active workers (worker ID)"
  }

  measure: count_all_terminations {
    label: "Terminated Workers"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql:
    {% if calendar_date._is_selected %}
      case when ${is_termination_day} = 1 then ${worker_id} end
     {% elsif calendar_month._is_selected %}
       case when ${was_terminated_this_month} = 1 then ${worker_id} end
     {% elsif calendar_quarter._is_selected %}
       case when ${was_terminated_this_quarter} = 1 then ${worker_id} end
     {% elsif calendar_year._is_selected %}
       case when ${was_terminated_this_year} = 1 then ${worker_id} end
    {% else %}
    case when ${is_termination_day} = 1 then ${worker_id} end
    {% endif %};;
    description: "Count of terminated workers (worker ID) on the selected date. If no date was selected, it shows the total terminated workers (worker ID)"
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

  measure: count_last_12_months_terminations {
    label: "Terminated Workers (Last 12 months)"
    group_label: "Headcount - Terminations"
    type: count_distinct
    sql: CASE WHEN ${was_terminated_last_12_months} = 1 THEN ${worker_id} END ;;
    description: "Count of workers terminated last 12 months."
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

  measure: average_headcount_year {
    label: "Active Workers (Year Average)"
    group_label: "Headcount - Active"
    type: number
    sql: (
      (${count_current_active_workers} + ${count_active_workers_beginning_of_year}) / 2
    ) ;;
    description: "Average of current workers and workers at the beginning of the year."
    value_format_name: "decimal_0"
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

  measure: ytd_attrition_pct {
    label: "YTD Attrition (%)"
    group_label: "Headcount - Terminations"
    type: number
    sql: CASE 
            WHEN ${average_headcount_year} = 0 THEN NULL
            ELSE ${count_year_terminations} * 1.0 / ${average_headcount_year}
        END ;;
    value_format_name: "percent_2"
    description: "Year-to-date attrition rate, calculated as YTD terminations divided by average headcount."
  }

  measure: ytd_retention_pct {
    label: "YTD Retention (%)"
    group_label: "Headcount - Terminations"
    type: number
    sql: CASE 
            WHEN ${average_headcount_year} = 0 THEN NULL
            ELSE 1 - ${count_year_terminations} * 1.0 / ${average_headcount_year}
        END ;;
    value_format_name: "percent_2"
    description: "Year-to-date retention rate, calculated as 1 - (YTD terminations divided by average headcount)."
  }

#}

}
