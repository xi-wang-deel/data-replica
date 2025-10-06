view: paygroup_cases {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.paygroup_cases
   -- if prod -- analytics.customer_success.paygroup_cases
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MONIKA_PAVLOVA' ;;
## Created date:10/25/24;;
## Updated date:10/25/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: case_number {
    primary_key: yes
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.case_number ;;
    description: "Paygroup case number - unique identifier."
  }

  dimension: client_legal_name {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.client_legal_name ;;
    description: "Paygroup client legal entity name."
  }

  dimension: client_group_name {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.client_group_name ;;
    description: "Paygroup client group name."
  }

  dimension: country {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.country ;;
    description: "Paygroup countries."
  }

  dimension: implementation_manager_email {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.implementation_manager_email ;;
    description: "Email of the paygroup implementation manager (implementation manager corresponds to onboarding manager in Deel)"
  }

  dimension: implementation_phase {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.implementation_phase ;;
    description: "Paygroup implementation phase (stage)."
  }

  dimension: actual_implementation_phase {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.actual_implementation_phase ;;
    description: "Paygroup actual implementation phase (stage)."
  }

  dimension: paying_frequency {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.paying_frequency ;;
    description: "Paygroup paying_frequency."
  }

  dimension: module {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.module ;;
    description: "Paygroup has different Modules (Payrollm eClaims, E-Leave, etc.)."
  }

  dimension: contract_billing_type {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.contract_billing_type ;;
    description: "Can be Direct Billing, Immedis, CloudPay, SDWORKS."
  }

  dimension: implementation_status {
    group_label: "Paygroup Case Dimensions"
    type: string
    sql: ${TABLE}.implementation_status ;;
    description: "Paygroup implementation status (= onboarding status)."
  }

  dimension_group: estimated_live_implementation {
    group_label: "Paygroup Case Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.estimated_live_date_implementation ;;
    description: "Target go live date."
  }

  dimension_group: estimated_live_sales {
    group_label: "Paygroup Case Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.estimated_live_date_sales ;;
    description: "Planned go live date."
  }

  dimension_group: actual_go_live {
    group_label: "Paygroup Case Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.actual_go_live_date ;;
    description: "Actual go live date."
  }

  dimension_group: contract {
    group_label: "Paygroup Case Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_date ;;
    description: "Date of the contract (payasia)."
  }

#}

}
