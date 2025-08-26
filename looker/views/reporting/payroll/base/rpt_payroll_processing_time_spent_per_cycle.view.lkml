view: rpt_payroll_processing_time_spent_per_cycle {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_processing_time_spent_per_cycle
   -- if prod -- analytics.rpt_payroll.rpt_payroll_processing_time_spent_per_cycle
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:04/07/2025;;
## Updated date:04/07/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Identify the payroll event (cycle)"
  }

  dimension: payroll_event_type {
    type: string
    sql: ${TABLE}.payroll_event_type ;;
    description: "Payroll event type. E.g, 'REGULAR'"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "The name of the legal entity"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Identify the entity running the payroll event"
  }

  dimension: payroll_legal_entity_country_code {
    type: string
    sql: ${TABLE}.payroll_legal_entity_country_code ;;
    description: "Payroll legal entity country code in alpha-2 format"
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}.experience_type ;;
    description: "Identifies the type of experience (GP or EOR) these settings refer to"
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]sql: ${TABLE}.cycle_start_date ;;
    description: "Cycle start date"
  }

  dimension_group: cycle_end {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_end_date ;;
    description: "Cycle end date"
  }

  dimension_group: last_payroll_submitted {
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
    sql: ${TABLE}.last_payroll_submitted_at ;;
    description: "Last date the client submitted the payroll report"
  }

  dimension: task_name_ed {
    type: string
    sql: ${TABLE}.task_name_ed ;;
    description: "The editted task name"
  }

  dimension: task_template_id {
    type: number
    sql: ${TABLE}.task_template_id ;;
    description: "Template id for task"
  }

  dimension: payroll_current_version {
    type: number
    sql: ${TABLE}.payroll_current_version ;;
    description: "Current version of the same payroll cycle"
  }

  dimension_group: task_completed {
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
    sql: ${TABLE}.task_completed_at ;;
    description: "Timestamp the task was completed at"
  }

  dimension: previous_completed_task_name {
    type: string
    sql: ${TABLE}.previous_completed_task_name ;;
    description: "The name of the previous task completed"
  }

  dimension_group: previous_completed_task {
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
    sql: ${TABLE}.previous_completed_task_at ;;
    description: "The previous task completed at timestamp"
  }

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: time_to_complete_hours {
    type: number
    sql: ${TABLE}.time_to_complete_hours ;;
    description: "Time to complete the task in hours"
  }

  dimension: time_to_complete_weekday_hours {
    type: number
    sql: ${TABLE}.time_to_complete_weekday_hours ;;
    description: "Time to complete the task in hours excluding weekends"
  }

  dimension: time_to_complete_weekday_hours_justified {
    type: number
    sql: ${TABLE}.time_to_complete_weekday_hours_justified ;;
    description: "Time to complete the task in hours excluding weekends but will include weekends if the PRM works on the weekend or if the due date is during the weekend"
  }

  dimension: time_to_complete_weekdays_justified {
    type: number
    sql: ${TABLE}.time_to_complete_weekdays_justified ;;
    description: "Time to complete the task in days excluding weekends but will include weekends if the PRM works on the weekend or if the due date is during the weekend"
  }

  dimension: time_to_complete_days {
    type: number
    sql: ${TABLE}.time_to_complete_days ;;
    description: "Time to complete the task in days"
  }

  dimension: time_to_complete_weekdays {
    type: number
    sql: ${TABLE}.time_to_complete_weekdays ;;
    description: "Time to complete the task in days excluding weekends"
  }

  dimension: country_active_contracts {
    type: number
    sql: ${TABLE}.country_active_contracts ;;
    description: "The number of active countracts aggregated by country, by cycle month and experience type"
  }

  dimension: country_maturity {
    type: string
    sql: ${TABLE}.country_maturity ;;
    description: "The country maturity level defined by the country active contracts. E.g, 'Mature'."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: avg_hours_to_complete_tasks {
    type: average
    description: "Average hours to complete task excluding weekends"
    sql: ${time_to_complete_weekday_hours_justified} ;;
    value_format: "0.0 \" h\""
    group_label: "Time to Complete Task Metric"
    filters: [time_to_complete_weekday_hours_justified: ">0"]
  }

  measure: min_hours_complete_tasks {
    type: min
    sql: ${time_to_complete_weekday_hours_justified} ;;
    description: "Minimum hours to complete tasks excluding weekends"
    value_format: "0.0 \" h\""
    drill_fields: [detail*]
    filters: [time_to_complete_weekday_hours_justified: ">0"]
  }

  measure: max_hours_complete_tasks {
    type: max
    sql: ${time_to_complete_weekday_hours_justified} ;;
    description: "Maximum hours to complete tasks excluding weekends"
    value_format: "0.0 \" h\""
    drill_fields: [detail*]
    filters: [time_to_complete_weekday_hours_justified: ">0"]
  }

  measure: median_hours_complete_tasks {
    type: number
    sql: median(case when ${time_to_complete_weekday_hours_justified} > 0 then ${time_to_complete_weekday_hours_justified} else null end) ;;
    description: "Median hours to complete tasks excluding weekends"
    value_format: "0.0 \" h\""
    drill_fields: [detail*]
  }

  measure: 10th_percentile_hours_complete_tasks {
    type: number
    sql: percentile_cont(0.1) within group (order by
    case when ${time_to_complete_weekday_hours_justified} > 0 then ${time_to_complete_weekday_hours_justified} else null end
    );;
    description: "10th percentile in the range of hours to complete tasks excluding weekends"
    value_format: "0.0 \" h\""
    drill_fields: [detail*]
  }

  measure: 25th_percentile_hours_complete_tasks {
    type: number
    sql: percentile_cont(0.25) within group (order by
    case when ${time_to_complete_weekday_hours_justified} > 0 then ${time_to_complete_weekday_hours_justified} else null end
    );;
    description: "25th percentile in the range of hours to complete tasks excluding weekends"
    value_format: "0.0 \" h\""
    drill_fields: [detail*]
  }

  measure: 75th_percentile_hours_complete_tasks {
    type: number
    sql: percentile_cont(0.75) within group (order by
    case when ${time_to_complete_weekday_hours_justified} > 0 then ${time_to_complete_weekday_hours_justified} else null end
    );;
    description: "75th percentile in the range of hours to complete tasks excluding weekends"
    value_format: "0.0 \" h\""
    drill_fields: [detail*]
  }

  measure: 90th_percentile_hours_complete_tasks {
    type: number
    sql: percentile_cont(0.9) within group (order by
    case when ${time_to_complete_weekday_hours_justified} > 0 then ${time_to_complete_weekday_hours_justified} else null end
    );;
    description: "90th percentile in the range of hours to complete tasks excluding weekends"
    value_format: "0.0 \" h\""
    drill_fields: [detail*]
  }

  measure: total_hours_to_complete_tasks {
    type: sum
    description: "Total hours to complete task excluding weekends"
    sql: ${time_to_complete_weekday_hours_justified} ;;
    value_format: "0.0 \" h\""
    group_label: "Time to Complete Task Metric"
    filters: [time_to_complete_weekday_hours_justified: ">0"]
    drill_fields: [legal_entity_name, task_name_ed, time_to_complete_weekday_hours_justified]
  }

  measure: total_days_to_complete_tasks {
    type: number
    description: "Total days to complete task excluding weekends"
    sql: ${total_hours_to_complete_tasks}/24 ;;
    value_format: "0.00 \" d\""
    group_label: "Time to Complete Task Metric"
    drill_fields: [detail*]
  }

  measure: count_milestone_tasks {
    type: count
    description: "Count milestone tasks"
    drill_fields: [legal_entity_name, task_template_id, task_name_ed, time_to_complete_weekday_hours]
  }

#{

  set: detail {
    fields: [legal_entity_name, payroll_event_id, cycle_start_date, cycle_end_date, task_name_ed, time_to_complete_weekday_hours]
  }
#}




#}

}
