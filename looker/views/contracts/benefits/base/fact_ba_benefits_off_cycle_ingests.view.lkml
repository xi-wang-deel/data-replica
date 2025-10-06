view: fact_ba_benefits_off_cycle_ingests {
  sql_table_name:
   -- if dev -- dev_analytics.benefits.fact_ba_benefits_off_cycle_ingests
   -- if prod -- analytics.benefits.fact_ba_benefits_off_cycle_ingests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ARJAN_VERHEIJEN' ;;
## Created date:07/29/25;;
## Updated date:07/29/25;;
## Description:'Table surfaces all info related to off cycle benefits';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: off_cycle_ingests_id {
    type: string
    sql: ${TABLE}.off_cycle_ingests_id ;;
    description: "ID of the Off Cycle ingest entry."
    primary_key: yes
    hidden: yes
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Unique identifier for the row."
  }

  dimension: benefit_id {
    type: number
    sql: ${TABLE}.benefit_id ;;
    description: "The benefit id that this Off Cycle benefit exception applies to"
    hidden: yes
  }

  dimension: benefit_name {
    group_label: "Benefit info"
    type: string
    sql: ${TABLE}.benefit_name ;;
    description: "Name of benefit associated with the Off Cycle contract."
  }

  dimension: payroll_month {
    group_label: "Dates"
    type: string
    sql: ${TABLE}.payroll_month ;;
    description: "Payroll month of the Off Cycle contract."
  }

  dimension: enrollment_status {
    group_label: "Benefit info"
    type: string
    sql: ${TABLE}.enrollment_status ;;
    description: "Enrollment status of the Off Cycle."
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of off-cycle ingestion."
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Processing status of the Off Cycle ingest."
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Country code of the contract."
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of the contract."
  }

  dimension: employee_selected_plan_name {
    group_label: "Benefit info"
    type: string
    sql: ${TABLE}.employee_selected_plan_name ;;
    description: "Plan name selected by the employee."
  }

  dimension: employee_selected_provider_name {
    group_label: "Benefit info"
    type: string
    sql: ${TABLE}.employee_selected_provider_name ;;
    description: "Provider name selected by the employee."
  }

  dimension: final_client_contribution_local {
    type: number
    sql: ${TABLE}.final_client_contribution_local ;;
    description: "Final client contribution in local currency for Off Cycle."
    hidden: yes
  }

  dimension: final_employee_contribution_local {
    type: number
    sql: ${TABLE}.final_employee_contribution_local ;;
    description: "Final employee contribution in local currency for Off Cycle."
    hidden: yes
  }

  dimension: final_client_contribution_usd {
    type: number
    sql: ${TABLE}.final_client_contribution_usd ;;
    description: "Final client contribution in US dollars for Off Cycle."
    hidden: yes
  }

  dimension: final_employee_contribution_usd {
    type: number
    sql: ${TABLE}.final_employee_contribution_usd ;;
    description: "Final employee contribution in US dollars for Off Cycle."
    hidden: yes
  }

  dimension_group: created_at {
    group_label: "Dates"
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
    sql: ${TABLE}.created_at ;;
    description: "Date the Off Cycle ingest entry was created."
  }

  dimension_group: updated_at {
    group_label: "Dates"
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
    sql: ${TABLE}.updated_at ;;
    description: "Date the Off Cycle ingest entry was last updated."
  }

#}

}
