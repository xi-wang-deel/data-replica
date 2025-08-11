view: fact_prp_case_logs {
  sql_table_name: 
   -- if dev -- dev_people_analytics.dbt_admin.fact_prp_case_logs
   -- if prod -- people_analytics.dbt_admin.fact_prp_case_logs
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:08/11/25;;
## Updated date:08/11/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "The primary key of the table"
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "A unique identifier assigned to a worker in the HR system."
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "The full name of the worker or employee."
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "The country where the worker is employed."
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The geographic region where the worker is employed."
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "The currency in which financial transactions, including compensation, are recorded."
  }

  dimension: worker_type {
    type: string
    sql: ${TABLE}.worker_type ;;
    description: "The classification of a worker, such as full-time (fte) or contractor."
  }

  dimension: is_manager {
    type: yesno
    sql: ${TABLE}.is_manager ;;
    description: "A boolean value indicating whether the worker holds a managerial position."
  }

  dimension: manager {
    type: string
    sql: ${TABLE}.manager ;;
    description: "The direct supervisor or manager of the worker."
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The organizational unit or division where the employee works."
  }

  dimension: department_head {
    type: string
    sql: ${TABLE}.department_head ;;
    description: "The leader or manager in charge of a specific department."
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "The official designation or name of a worker’s role within the organization."
  }

  dimension_group: start_date {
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
    sql: ${TABLE}.start_date ;;
    description: "The date when the worker officially started employment."
  }

  dimension: tenure_months {
    type: number
    sql: ${TABLE}.tenure_months ;;
    description: "The total duration of an employee’s service in months."
  }

  dimension: case_type {
    type: string
    sql: ${TABLE}.case_type ;;
    description: "The classification of a case based on its nature or purpose."
  }

  dimension: case_status {
    type: string
    sql: ${TABLE}.case_status ;;
    description: "The current state or progress of a case, such as open, closed, or on hold."
  }

  dimension: case_details {
    type: string
    sql: ${TABLE}.case_details ;;
    description: "Additional information or notes related to a specific case."
  }

  dimension_group: intake_date {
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
    sql: ${TABLE}.intake_date ;;
    description: "The date when a case or process was initially recorded or submitted."
  }

  dimension: prp_case_owner {
    type: string
    sql: ${TABLE}.prp_case_owner ;;
    description: "The individual responsible for managing the case."
  }

  dimension: assigned_hrbp {
    type: string
    sql: ${TABLE}.assigned_hrbp ;;
    description: "The Human Resources Business Partner (HRBP) assigned to a worker or case."
  }

  dimension: disciplinary_action {
    type: string
    sql: ${TABLE}.disciplinary_action ;;
    description: ""
  }

  dimension_group: pip_start_date {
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
    sql: ${TABLE}.pip_start_date ;;
    description: ""
  }

  dimension_group: pip_close_date {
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
    sql: ${TABLE}.pip_close_date ;;
    description: ""
  }

  dimension_group: prp_closed_date {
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
    sql: ${TABLE}.prp_closed_date ;;
    description: "The date when the case was officially closed."
  }

  dimension: outcome {
    type: string
    sql: ${TABLE}.outcome ;;
    description: "The final resolution or result of a case or process."
  }

  dimension: notice_period_paid {
    type: string
    sql: ${TABLE}.notice_period_paid ;;
    description: "Indicates what was the employee's notice period."
  }

  dimension: severance {
    type: number
    sql: ${TABLE}.severance ;;
    description: "The financial compensation provided to an employee upon termination."
  }

  dimension_group: planned_term_date {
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
    sql: ${TABLE}.planned_term_date ;;
    description: "The scheduled date for the worker’s termination or departure."
  }

  dimension: exit_interview_status {
    type: string
    sql: ${TABLE}.exit_interview_status ;;
    description: "The status of the exit interview."
  }

#}

}
