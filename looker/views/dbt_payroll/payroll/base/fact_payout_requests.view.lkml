view: fact_payout_requests {
  label: "fact_payout_requests"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_payout_requests
   -- if prod -- analytics.dbt_payroll.fact_payout_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 07/17/24;;
## Updated date: 07/17/24;;
## Description: Looker view model that stores all payout requests, including excluded ones;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      payout_package_id,
      payroll_event_id,
      contract_oid,
      amount,
      informational_status,
      payout_request_due_date_date,
      fact_payout_packages.payout_type
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payout_request_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.payout_request_id ;;
    group_label: "IDs"
    description: "PK. It is the identification of payout requests"
  }

  dimension: payout_package_id {
    type: string
    sql: ${TABLE}.payout_package_id ;;
    group_label: "IDs"
    description: "Reference to payout package table"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    group_label: "IDs"
    description: "Reference to payroll cycle table"
  }

  dimension: third_party_id {
    type: string
    sql: ${TABLE}.third_party_id ;;
    group_label: "IDs"
    description: "Third party table reference"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    group_label: "IDs"
    description: "Contract hashed ID"
  }

  dimension: employee_id {
    type: string
    sql: ${TABLE}.employee_id ;;
    group_label: "IDs"
    description: ""
  }

  dimension: bank_reference {
    type: string
    sql: ${TABLE}.bank_reference ;;
    group_label: "Request Information"
    description: "First bank reference"
  }

  dimension: last_payout_request_status {
    type: string
    sql: ${TABLE}.last_payout_request_status ;;
    group_label: "Request Information"
    description: "The last status for the payout request"
  }

  dimension: payout_request_payment_timeliness {
    type: string
    sql: ${TABLE}.payout_request_payment_timeliness ;;
    group_label: "Request Information"
    description: "'on_time' - when last payment date is the due date
                  'late' - when the last payment is after the due date
                  'early' - when the last payment is before the due date
                  'due_today' - there is no payment date and the due date is today
                  'overdue' - there is no payment date and the due date is overdue
                  'due_later' - there is no payment date and the due date is in the future
                  'missing_due_date_and_not_paid' - there is no payment date and no due date
                  'missing_due_date_and_paid' - there is a payment date, but no due date"
  }

  dimension: third_party_default_payer {
    type: string
    sql: ${TABLE}.third_party_default_payer ;;
    group_label: "Request Information"
    description: "Payer type for liabilities payout packages"
  }

  dimension: informational_status {
    type: string
    sql: ${TABLE}.informational_status ;;
    group_label: "Request Information"
    description: "Define if the request is paid by client or by deel, for filter by CFMs"
  }

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    group_label: "Request Information"
    description: "Amount paid in local currency"
  }

  dimension_group: payout_request_due_date {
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
    sql: ${TABLE}.payout_request_due_date ;;
    description: "Expected date to pay the payout request"
  }

  dimension_group: first_request_created {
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
    sql: ${TABLE}.first_request_created_at ;;
    description: "First date when the payout request was created"
  }

  dimension_group: last_request_created {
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
    sql: ${TABLE}.last_request_created_at ;;
    description: "Last date when the payout request was created. The same payout request can be create multiples times by manual processes"
  }

  dimension_group: first_request_approved {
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
    sql: ${TABLE}.first_request_approved_at ;;
    description: "First date when the payout request was approved"
  }

  dimension_group: last_request_approved {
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
    sql: ${TABLE}.last_request_approved_at ;;
    description: "Last date when the payout request was approved"
  }

  dimension_group: first_request_payment_done {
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
    sql: ${TABLE}.first_request_payment_done_at ;;
    description: "First date when the payout request was concluded"
  }

  dimension_group: last_request_payment_done {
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
    sql: ${TABLE}.last_request_payment_done_at ;;
    description: "Last date when the payout request was considered concluded."
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  measure: count_payout_requests {
    type: count_distinct
    sql: ${payout_request_id} ;;
    description: "Count of payout requests"
    drill_fields: [detail*]
  }

  measure: count_payout_packages {
    type: count_distinct
    sql: ${payout_package_id} ;;
    description: "Count of payout packages"
    drill_fields: [detail*]
  }

#}

}
