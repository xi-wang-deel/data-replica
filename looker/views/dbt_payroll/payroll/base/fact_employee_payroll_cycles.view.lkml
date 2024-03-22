view: fact_employee_payroll_cycles {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.fact_employee_payroll_cycles
    -- if prod -- analytics.dbt_payroll.fact_employee_payroll_cycles
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:11/23/2023;;
## Updated date:11/23/23;;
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

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "legal entity id"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "payroll event id"
  }

  dimension: cycle_start_date {
    type: date
    sql: ${TABLE}.cycle_start_date ;;
    description: "Payroll event/cycle start date"
  }

  dimension: cycle_end_date {
    type: date
    sql: ${TABLE}.cycle_end_date ;;
    description: "Payroll event/cycle end date"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform."
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO"
  }

  dimension: active_employee_recurring_items {
    type: number
    sql:  ${TABLE}.active_employee_recurring_items ;;
    description: "Dimension with the count of recurring items related to that Employment in that a specific payroll cycle"
  }

  dimension: amount_recurring_items {
    type: number
    sql:  ${TABLE}.amount_recurring_items ;;
    description: "Dimension with the sum of the amount for recurring items related to that Employment in that a specific payroll cycle"
  }

  dimension: has_employee_recurring_items {
    type: yesno
    sql:  ${TABLE}.has_employee_recurring_items ;;
    description: "Boolean indicating whether that Employment in that specific payroll cycle has recurring items"
  }

  dimension: has_payment_request_completed {
    type: yesno
    sql: ${TABLE}.has_payment_request_completed ;;
    description: "Boolean field indicated whether the employee has their payment request completed in that payroll cycle"
  }

  dimension_group: payment_request_completed_at {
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
    sql: ${TABLE}.payment_request_completed_at ;;
    description: "timestamp when the payment request was completed"
  }

  dimension_group: payment_request_initiated_at {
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
    sql: ${TABLE}.PAYMENT_REQUEST_INITIATED_AT ;;
    description: "Timestamp to denote when the payment part was initiated by API"
  }

  dimension_group: payment_request_execution_date {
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
    sql: ${TABLE}.PAYMENT_REQUEST_EXECUTION_DATE ;;
    description: "The date when the payment_request_part should be executed to reach the beneficiary's bank account on time"
  }

  dimension_group: payment_request_max_arrival_time {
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
    sql: ${TABLE}.PAYMENT_REQUEST_MAX_ARRIVAL_TIME ;;
    description: "Timestamp to specify max date when the money for this payment request is supposed to reach the beneficiary’s bank account. This is used mostly for filtering and running payroll however it’s NOT used for the actual payment process, so it is NOT guaranteed in any how that the money will actually arrive by this date"
  }

  dimension_group: payment_request_created_at {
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
    sql: ${TABLE}.payment_request_created_at ;;
    description: ""
  }

  dimension_group: first_payroll_submitted_at {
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
    sql: ${TABLE}.first_payroll_submitted_at ;;
    description: ""
  }

  dimension_group: pay_cycle_due_date {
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
    sql: ${TABLE}.pay_cycle_due_date ;;
    description: "payroll cycle's expected date to have payment requests completed"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }
#}

}
