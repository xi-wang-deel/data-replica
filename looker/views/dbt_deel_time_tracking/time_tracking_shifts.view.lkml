## Owner: Luiza Milene
## Cretion Date: 2023-09-26
## Objective: This view shows time tracking data at shift level and contract information related to it

view: time_tracking_shifts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_time_tracking.deel_time_tracking
    -- if prod -- analytics.dbt_deel_time_tracking.deel_time_tracking
    ;;

  dimension: shift_id {
    description:" Unique identifier of table"
    primary_key: yes
    type: string
    sql: ${TABLE}.shift_id  ;;
  }

  dimension: time_sheet_id {
    description:"Reference to the time sheet this shift belongs"
    type: string
    sql: ${TABLE}.time_sheet_id  ;;
  }

  dimension_group: shift_created_at {
    description:"Timestamp of the shift creation date"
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
  }

  dimension_group: shift_start {
    description:"Timestamp of the time the shift starts"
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
  }

  dimension_group: shift_end {
    description:"Timestamp of the time the shift ends"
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
  }

  dimension: shift_description {
    description:"Description of what was done on this shift"
    type: string
    sql: ${TABLE}.shift_description ;;
  }

  dimension: shift_type {
    description:"The type of time entry i.e. regular, manual overtime"
    type: string
    sql: ${TABLE}.shift_type ;;
  }

  dimension: shift_total_hours {
    description:"Sum of the total hours registered on this shift"
    type: number
    sql: ${TABLE}.shift_total_hours ;;
  }

  dimension: shift_total_break {
    description:"Sum of the total breaks registered hours on this shift"
    type: number
    sql: ${TABLE}.shift_total_break ;;
  }

  dimension: shift_worked_hours {
    description:"Sum of the total worked registered hours on this shift"
    type: number
    sql: ${TABLE}.shift_worked_hours ;;
  }

  dimension_group: shift_approval_due {
    description:"Timestamp of the time the shift is due to be approved"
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
    sql: ${TABLE}.shift_approved_due_date ;;
  }

  dimension: time_sheet_status {
    description:"Current status of the the time sheet, the initial state is normally waiting approva"
    type: string
    sql: ${TABLE}.time_sheet_status ;;
  }

  dimension: cycle_start_date {
    description:"Date the cycle starts"
    type: date
    sql: ${TABLE}.cycle_start_date ;;
  }

  dimension: cycle_end_date {
    description:"Date the cycle ends"
    type: date
    sql: ${TABLE}.cycle_end_date ;;
  }

  dimension_group: cycle_lock {
    description:"Timestamp of the time the cycle was locked"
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
    sql: ${TABLE}.cycle_lock_at ;;
  }

  dimension: cycle_rank {
    description:"Rank of cycle per employee in ascending order"
    type: number
    sql: ${TABLE}.cycle_rank ;;
  }

  dimension: days_in_cycle {
    description:"Number of days between cycle start and end dates"
    type: number
    sql: ${TABLE}.days_in_cycle ;;
  }

  dimension: weekdays_in_cycle {
    description:"Number of weekdays between cycle start and end dates"
    type: number
    sql: ${TABLE}.weekdays_in_cycle ;;
  }

  dimension: submission_cut_off_date {
    description:"One day after the cycle ends"
    type: date
    sql: ${TABLE}.submission_cut_off_date ;;
  }

  dimension: contract_oid {
    description:"contract oid of the shift owner"
    type: string
    sql: ${TABLE}.contract_oid ;;
  }

  dimension: employee_contract_id {
    description:"employee contract id of the shift owner"
    type: string
    sql: ${TABLE}.employee_contract_id ;;
  }

  dimension: contract_type {
    description:"type of contract owned by shift owner"
    type: string
    sql: ${TABLE}.contract_type ;;
  }

  dimension: contract_country {
    description:"Country where the contract of shift owner is valid"
    type: string
    sql: ${TABLE}.contract_country;;
  }

  dimension: is_hourly {
    description:"Flags if shift owner has an hourly contract"
    type: yesno
    sql: ${TABLE}.is_hourly;;
  }

  dimension: contract_hourly_rate {
    description:"Hourly salary defined at contract creation"
    type: number
    sql: ${TABLE}.contract_hourly_rate;;
  }

  dimension: worker_name {
    description:"Name on contract of shift owner"
    type: number
    sql: ${TABLE}.name;;
  }

  dimension: invited_client_email {
    description:"Email of client associated with shift owner"
    type: string
    sql: ${TABLE}.invited_client_email;;
  }

  dimension: client_profile_id {
    description:"ID of client associated with shift owner"
    type: string
    sql: ${TABLE}.client_profile_id;;
  }

  dimension: client_team_id {
    description:"team ID of the client"
    type: string
    sql: ${TABLE}.client_team_id ;;
  }

  dimension: contract_status {
    description:"Current status of contract associated with shift owner"
    type: string
    sql: ${TABLE}.contract_status;;
  }

  dimension: contract_id {
    description:"ID of contract associated with shift owner"
    type: string
    sql: ${TABLE}.contract_id;;
  }

  dimension: admin_dash_link {
    description:"Deel dash link for shift owner"
    type: string
    sql: ${TABLE}.admin_dash_link;;
  }

  dimension: work_hours_per_week {
    description:"Expected total of weekly working hours according to shift owner's contract"
    type: string
    sql: ${TABLE}.work_hours_per_week;;
  }

  dimension_group: contract_created {
    description:"When the contract was created"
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
  }


}
