view: rpt_payroll_processing_time_efficiency {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_processing_time_efficiency
   -- if prod -- analytics.rpt_payroll.rpt_payroll_processing_time_efficiency
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:03/11/2025;;
## Updated date:03/11/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key of the table"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Identify the payroll event (cycle)"
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: datetime
    sql: ${TABLE}.cycle_start_date ;;
    description: "Start date of payroll cycle"
  }

  dimension_group: cycle_end {
    type: time
    datatype: datetime
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    sql: ${TABLE}.cycle_end_date ;;
    description: "End date of payroll cycle"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Identify the entity running the payroll event"
  }

  dimension: assigned_user_id {
    type: number
    sql: ${TABLE}.assigned_user_id ;;
    description: "Unique ID of the user linked to the admin profile"
  }

  dimension: assigned_role {
    type: string
    sql: ${TABLE}.assigned_role ;;
    description: "Name of the assignment eg Payroll Regional Lead, Legal - MSA, Mobility Regional Lead"
  }

  dimension: assigned_full_name {
    type: string
    sql: ${TABLE}.assigned_full_name ;;
    description: "Full name of the admin profile"
  }

  dimension: assigned_email {
    type: string
    sql: ${TABLE}.assigned_email ;;
    description: "Deel email of the admin profile"
  }

  dimension: cycle_type {
    type: string
    sql: ${TABLE}.cycle_type ;;
    description: "Indicates the type of payroll event"
  }

  dimension: payroll_event_type {
    type: string
    sql: ${TABLE}.payroll_event_type ;;
    description: "The payroll event type. E.g, REGULAR"
  }

  dimension: is_native_engine {
    type: yesno
    sql: ${TABLE}.is_native_engine ;;
    description: "TRUE if the payroll is processed using native engine ( vendor = 'PAYSPACE' )"
  }

  dimension: expected_time_to_process_payroll {
    type: number
    sql: ${TABLE}.expected_time_to_process_payroll ;;
    description: "Time difference in days from the first payroll submission to the expected payroll publishing date in the payroll calendar"
  }


  dimension: actual_time_to_process_payroll {
    type: number
    sql: ${TABLE}.actual_time_to_process_payroll ;;
    description: "Time difference in days from the first payroll submission to the expected payroll publishing date in the payroll calendar"
  }

##################
#---MEASURE---#
##################


  measure: min_actual_time_to_process_payroll {
    type: number
    sql: min(${TABLE}.actual_time_to_process_payroll) ;;
    description: "Minimum actual time difference in days from the first payroll submission to the first payroll publishing"
    value_format: "0.00"
    drill_fields: [detail*]
  }

  measure: max_actual_time_to_process_payroll {
    type: number
    sql: max(${TABLE}.actual_time_to_process_payroll) ;;
    description: "maximum actual time difference in days from the first payroll submission to the first payroll publishing"
    value_format: "0.00"
    drill_fields: [detail*]
  }

  measure: avg_actual_time_to_process_payroll {
    type: average
    sql: ${TABLE}.actual_time_to_process_payroll ;;
    description: "Average actual time difference in days from the first payroll submission to the first payroll publishing"
    value_format: "0.00"
  }

  measure: median_actual_time_to_process_payroll {
    type: number
    sql: median(${TABLE}.actual_time_to_process_payroll) ;;
    description: "Median actual time difference in days from the first payroll submission to the expected payroll publishing"
    value_format: "0.00"
  }

  measure: min_expected_time_to_process_payroll {
    type: number
    sql: min(${TABLE}.expected_time_to_process_payroll) ;;
    description: "Minimum time difference in days from the first payroll submission to the expected payroll publishing date in the payroll calendar"
    value_format: "0.00"
    drill_fields: [detail*]
  }

  measure: max_expected_time_to_process_payroll {
    type: number
    sql: max(${TABLE}.expected_time_to_process_payroll) ;;
    description: "Maximum time difference in days from the first payroll submission to the expected payroll publishing date in the payroll calendar"
    value_format: "0.00"
    drill_fields: [detail*]
  }

  measure: avg_expected_time_to_process_payroll {
    type: average
    sql: ${TABLE}.expected_time_to_process_payroll ;;
    description: "Average time difference in days from the first payroll submission to the expected payroll publishing date in the payroll calendar"
    value_format: "0.00"
  }

  measure: median_expected_time_to_process_payroll {
    type: number
    sql: median(${TABLE}.expected_time_to_process_payroll) ;;
    description: "Median time difference in days from the first payroll submission to the expected payroll publishing date in the payroll calendar"
    value_format: "0.00"
  }

  measure: count_payslips_published {
    type: sum_distinct
    sql_distinct_key: ${payroll_event_id} ;;
    sql: ${TABLE}.count_payslips_published ;;
    description: "Count distinct numbers of payslips published in that cycle"
    value_format: "#,##0"
  }

  measure: count_prm_working {
    type: count_distinct
    sql: ${TABLE}.assigned_user_id ;;
    filters: [assigned_role: "PRM"]
    description: "Count distinct numbers of PRM assigned to the entity by time the cycle ended"
    drill_fields: [assigned_email, assigned_full_name, assigned_role]
    value_format: "#,##0"

  }

  measure: payslips_per_prm{
    type: number
    sql: ${count_payslips_published}/nullif(${count_prm_working},0) ;;
    value_format: "0.00"
  }

    set: detail {
    fields: [payroll_event_id, dim_payroll_entities.payroll_legal_entity_id, dim_payroll_entities.legal_entity_name, cycle_start_date, cycle_end_date, expected_time_to_process_payroll, actual_time_to_process_payroll
    ]
  }


}
