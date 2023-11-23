view: fact_employee_payroll_cycles {
  label: "payroll"
  sql_table_name: dbt_payroll.fact_employee_payroll_cycles ;;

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
    type: string
    sql: ${TABLE}.unique_key ;;
    description: """"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: ""legal entity id""
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: ""payroll event id""
  }

  dimension: cycle_start_date {
    type: date
    sql: ${TABLE}.cycle_start_date ;;
    description: ""Payroll event/cycle start date""
  }

  dimension: cycle_end_date {
    type: date
    sql: ${TABLE}.cycle_end_date ;;
    description: ""Payroll event/cycle end date""
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: ""Hashed ID for the contract, used on Deel Platform.""
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: ""Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO""
  }

  dimension: has_payment_request_completed {
    type: yesno
    sql: ${TABLE}.has_payment_request_completed ;;
    description: ""boolean field indicated whether the employee has their payment request completed in that payroll cycle""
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
    description: ""timestamp when the payment request was completed""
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
    description: ""payroll cycle's expected date to have payment requests completed""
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
  measure: average_time_to_process_payroll_days {
    description: "Average time from first payroll submission to first payment request created"
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${TABLE}."first_payroll_submitted_at", ${TABLE}."payment_request_created_at");;
  }


#}

}

