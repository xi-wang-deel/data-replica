view: fact_employee_contracts_monthly {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_employees.fact_employee_contracts_monthly
   -- if prod -- people_analytics.dbt_employees.fact_employee_contracts_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:07/03/24;;
## Updated date:07/03/24;;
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
    description: "Surrogate key of contract_id and month fields."
  }

  dimension_group: month {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.month ;;
    description: "Date trunc of the date dimension"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Contract_oid from contracts table"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "ID of the contract"
  }

  dimension: hris_profile_id {
    type: string
    sql: ${TABLE}.hris_profile_id ;;
    description: "The profile id of a worker on Deel HRIS."
  }

  dimension: client_profile_id {
    type: string
    sql: ${TABLE}.client_profile_id ;;
    description: "Client profile ID"
  }

  dimension: client_legal_entity_id {
    type: string
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "Client legal entity ID"
  }

  dimension: contractor_profile_id {
    type: string
    sql: ${TABLE}.contractor_profile_id ;;
    description: "Link to the contractor profile ID"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
    1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: contract_type_group {
    type: string
    sql: ${TABLE}.contract_type_group ;;
    description: "Shows the type of contract. There are 3 main contract types deel has;
    1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
    2. EOR: eor
    3. Direct Employee
    a. GP: global_payroll
    b. HRIS: hris_direct_employee
    c. CMOD: contractor_outside_deel
    4. PEO: peo"
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job title for the contract"
  }

  dimension: compensation_rate {
    type: number
    sql: ${TABLE}.compensation_rate ;;
    description: "The compensation rate (gross value) in contract payment currency"
  }

  dimension: annualized_compensation_estimated {
    type: number
    sql: ${TABLE}.annualized_compensation_estimated ;;
    description: "Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: compensation_rate_usd {
    type: number
    sql: ${TABLE}.compensation_rate_usd ;;
    description: "The compensation rate (gross value) in USD. The FX rate used for conversion is the most recent value (current_date)"
  }

  dimension: annualized_compensation_estimated_usd {
    type: number
    sql: ${TABLE}.annualized_compensation_estimated_usd ;;
    description: "The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale"
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Boolean flag to identify if a contract is active on a given date. Note that we count a contract as active on the day of deactivation."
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
    description: "Date when the employment starts"
  }

  dimension_group: activated_at {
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
    sql: ${TABLE}.activated_at ;;
    description: "Timestamp where the contract becomes active (activation logic is different for each contract type)"
  }

  dimension_group: deactivated_at {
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
    sql: ${TABLE}.deactivated_at ;;
    description: "Timestamp where the contract becomes deactive (deactivation logic is different for each contract type)"
  }

  dimension_group: termination_end_date {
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
    sql: ${TABLE}.termination_end_date ;;
    description: "Actual end date associated with the termination object for the contract"
  }

  dimension: last_month_job_title {
    type: string
    sql: ${TABLE}.last_month_job_title ;;
    description: "The job title for the contract in the previous month"
  }

  dimension: was_hired_this_month {
    type: yesno
    sql: ${TABLE}.was_hired_this_month ;;
    description: "Boolean indicating if the worker was hired in the shown month"
  }

  dimension: is_active_first_day_of_month {
    type: yesno
    sql: ${TABLE}.is_active_first_day_of_month ;;
    description: "Boolean indicating if the worker was active in the first day of the shown month"
  }

  dimension: is_active_first_day_of_quarter {
    type: yesno
    sql: ${TABLE}.is_active_first_day_of_quarter ;;
    description: "Boolean indicating if the worker was active in the first day of quarter of the shown month"
  }

  dimension: is_active_first_day_of_year {
    type: yesno
    sql: ${TABLE}.is_active_first_day_of_year ;;
    description: "Boolean indicating if the worker was active in the first day of year of the shown month"
  }

  dimension: was_terminated_this_month {
    type: yesno
    sql: ${TABLE}.was_terminated_this_month ;;
    description: "Boolean indicating if the contract was terminated in this month"
  }

  dimension: was_job_title_changed {
    type: yesno
    sql: ${TABLE}.was_job_title_changed ;;
    description: "Boolean indicating if the job title for the contract was changed from the previous month to this month"
  }

  dimension: was_active_on_last_day_of_month {
    type: yesno
    sql: ${TABLE}.was_active_on_last_day_of_month ;;
    description: "Boolean indicating if the contract was active on the last day of month"
  }

  dimension: was_active_on_last_day_of_quarter {
    type: yesno
    sql: ${TABLE}.was_active_on_last_day_of_quarter ;;
    description: "Boolean indicating if the contract was active on the last day of quarter"
  }

  dimension: is_key_hire {
    type: yesno
    sql: ${TABLE}.is_key_hire ;;
    description: "Boolean indicating if the contract is a key hire: president , director or head"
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

  measure: count_active_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
  }

  measure: count_terminated_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    filters: [was_terminated_this_month: "yes"]
  }

  measure: turnover_rate {
    type: number
    sql: ${count_terminated_contracts} / ${count_active_contracts} ;;
    value_format_name: percent_2
  }
#}

}