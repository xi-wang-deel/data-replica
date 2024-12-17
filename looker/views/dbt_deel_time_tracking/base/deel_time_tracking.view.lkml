view: deel_time_tracking_new {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.deel_time_tracking_new
   -- if prod -- analytics.deel_hr.deel_time_tracking_new
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:05/07/24;;
## Updated date:05/07/24;;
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

  dimension: deel_time_tracking_id {
    type: string
    sql: ${TABLE}.deel_time_tracking_id ;;
    group_label: "Contract Dimensions"
    description: "unique key"
  }

  dimension: internal_contract_id {
    type: number
    sql: ${TABLE}.internal_contract_id ;;
    group_label: "Contract Dimensions"
    description: "The internal contract_id"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    group_label: "Contract Dimensions"
    description: "Contract_oid of the Time tracking contract"
  }

  dimension: employee_contract_id {
    type: string
    sql: ${TABLE}.employee_contract_id ;;
    group_label: "Contract Dimensions"
    description: "Employee_contract_id"
  }

  dimension: contract_legal_entity_id {
    type: number
    sql: ${TABLE}.contract_legal_entity_id ;;
    group_label: "Contract Dimensions"
    description: "The legal entity id of the Time tracking contract"
  }

  dimension: contract_hourly_rate {
    type: number
    sql: ${TABLE}.contract_hourly_rate ;;
    group_label: "Contract Dimensions"
    description: "Hourly rate defined at contract creation"
  }

  dimension: is_contract_hourly {
    type: yesno
    sql: ${TABLE}.is_contract_hourly ;;
    group_label: "Contract Dimensions"
    description: "Is the contract on hourly rate or not. Applies only to PAYG contracts"
  }

  dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
    group_label: "Contract Dimensions"
    description: "Contract country"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    group_label: "Contract Dimensions"
    description: "Contract type"
  }

  dimension_group: contract_created_at {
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
    sql: ${TABLE}.contract_created_at ;;
    group_label: "Contract Dimensions"
    description: "The creation date of the contract"
  }

  dimension: has_shift_in_last_month {
    type: yesno
    sql: ${TABLE}.has_shift_in_last_month ;;
    group_label: "Contract Dimensions"
    label: "Contract had a Shift in last month"
    description: "If the contract had a shift submission in the last month"
  }


##### SHIFT DIMENSIONS ######

  dimension: shift_id {
    type: number
    sql: ${TABLE}.shift_id ;;
    group_label: "Shifts Dimensions"
    description: "Shift Id"
  }

  dimension: hourly_report_id {
    type: string
    sql: ${TABLE}.hourly_report_id ;;
    group_label: "Shifts Dimensions"
    description: "Hourly report ID"
  }

  dimension: approval_request_id {
    type: string
    sql: ${TABLE}.approval_request_id ;;
    group_label: "Shifts Dimensions"
    description: "Approval request ID"
  }

  dimension_group: shift_created_at {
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
    sql: ${TABLE}.shift_created_at ;;
    group_label: "Shifts Dimensions"
    description: "The creation date of the shift"
  }

  dimension_group: shift_last_update_at {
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
    sql: ${TABLE}.shift_last_update_at ;;
    group_label: "Shifts Dimensions"
    description: "The last updated date of the shifts record"
  }

  dimension: shift_description {
    type: string
    sql: ${TABLE}.shift_description ;;
    group_label: "Shifts Dimensions"
    description: "Description of the shift"
  }

  dimension: shift_type {
    type: string
    sql: ${TABLE}.shift_type ;;
    group_label: "Shifts Dimensions"
    description: "Type of the shift"
  }

  dimension: shift_submit_type {
    type: string
    sql: ${TABLE}.shift_submit_type ;;
    group_label: "Shifts Dimensions"
    description: "How the shift was submitted"
  }

  dimension: shift_total_hours {
    type: number
    sql: ${TABLE}.shift_total_hours ;;
    group_label: "Shifts Dimensions"
    description: "The total hours of the shift"
  }

  dimension: shift_total_break {
    type: number
    sql: ${TABLE}.shift_total_break ;;
    group_label: "Shifts Dimensions"
    description: "The hours spent on Break"
  }

  dimension: shift_worked_hours {
    type: number
    sql: ${TABLE}.shift_worked_hours ;;
    group_label: "Shifts Dimensions"
    description: "Total worked hours"
  }

  dimension: shift_calculated_payment {
    type: number
    sql: ${TABLE}.shift_calculated_payment ;;
    value_format_name: decimal_2
    group_label: "Shifts Dimensions"
    description: "The due payment corresponding to the shift"
  }
  dimension: shift_is_half_day {
    type: yesno
    sql: ${TABLE}.shift_is_half_day ;;
    group_label: "Shifts Dimensions"
    description: "Whether the shift is half a day"
  }

  dimension_group: shift_start_at {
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
    sql: ${TABLE}.shift_start_at ;;
    group_label: "Shifts Dimensions"
    description: "Start timestamp of the shift"
  }

  dimension_group: shift_end_at {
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
    sql: ${TABLE}.shift_end_at ;;
    group_label: "Shifts Dimensions"
    description: "End timestamp of the shift"
  }

  dimension_group: shift_date_utc_start_at {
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
    sql: ${TABLE}.shift_date_utc_start_at ;;
    group_label: "Shifts Dimensions"
    description: "The local 00:00 timestamp of the shift start date, converted to UTC"
  }


##### SCHEDULE DIMENSIONS ######

  dimension: schedule_organization_id {
    type: number
    sql: ${TABLE}.schedule_organization_id ;;
    group_label: "Schedule Dimensions"
    description: "The organization id on which the schedule was assigned on"
  }

  dimension: schedule_employment_type {
    type: string
    sql: ${TABLE}.schedule_employment_type ;;
    group_label: "Schedule Dimensions"
    description: "The employment type of the schedule of the worker - Full time or Part time"
  }

  dimension: schedule_name {
    type: string
    sql: ${TABLE}.schedule_name ;;
    group_label: "Schedule Dimensions"
    description: "Name of the schedule"
  }

  dimension: work_hours_per_week {
    type: number
    sql: ${TABLE}.work_hours_per_week ;;
    group_label: "Schedule Dimensions"
    description: "Expected working hours per week"
  }

  dimension: daily_break_hours {
    type: number
    sql: ${TABLE}.daily_break_hours ;;
    group_label: "Schedule Dimensions"
    description: "Expected break hours per week"
  }

  dimension: is_schedule_default {
    type: yesno
    sql: ${TABLE}.is_schedule_default ;;
    group_label: "Schedule Dimensions"
    description: "Is the schedule by default or not"
  }

  dimension_group: schedule_created_at {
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
    sql: ${TABLE}.schedule_created_at ;;
    group_label: "Schedule Dimensions"
    description: "Creation timestapm of the schedule"
  }

  dimension: schedule_has_start_end_time {
    type: yesno
    sql: ${TABLE}.schedule_has_start_end_time ;;
    group_label: "Schedule Dimensions"
    description: "Does the schedule has a start or end times?"
  }

  dimension: schedule_has_work_duration {
    type: yesno
    sql: ${TABLE}.schedule_has_work_duration ;;
    group_label: "Schedule Dimensions"
    description: "Does the schedule has work duration?"
  }

  dimension: schedule_has_working_dates {
    type: yesno
    sql: ${TABLE}.schedule_has_working_dates ;;
    group_label: "Schedule Dimensions"
    description: "Does the schedule has working dates?"
  }

  dimension: is_salaried_eor_employee {
    type: yesno
    sql: ${TABLE}.is_salaried_eor_employee ;;
    group_label: "Schedule Dimensions"
    description: "Is the schedule for salaried EOR employee?"
  }

  dimension: is_salaried_direct_employee_payroll {
    type: yesno
    sql: ${TABLE}.is_salaried_direct_employee_payroll ;;
    group_label: "Schedule Dimensions"
    description: "Is the schedule for salaried direct employee?"
  }

  dimension: is_hourly_direct_employee_payroll {
    type: yesno
    sql: ${TABLE}.is_hourly_direct_employee_payroll ;;
    group_label: "Schedule Dimensions"
    description: "Is the schedule for hourly direct employee?"
  }

  dimension: is_hourly_eor_employee {
    type: yesno
    sql: ${TABLE}.is_hourly_eor_employee ;;
    group_label: "Schedule Dimensions"
    description: "Is the schedule for hourly EOR employee?"
  }

  dimension: schedule_id {
    type: number
    sql: ${TABLE}.schedule_id ;;
    group_label: "Schedule Dimensions"
    description: "The ID of the schedule"
  }




#}

##################
#----MEASURES----#
##################

#{

  # measure: count {
  #   hidden: no
  #   type: count
  #   drill_fields: [detail*]
  # }

#}

}
