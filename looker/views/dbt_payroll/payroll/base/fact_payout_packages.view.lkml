view: fact_payout_packages {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_payout_packages
   -- if prod -- analytics.dbt_payroll.fact_payout_packages
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:06/19/2024;;
## Updated date:06/19/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      payout_package_id,
      legal_entity_id,
      legal_entity_name,
      name,
      number_of_payout_requests,
      amount,
      payer_type
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payout_package_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.payout_package_id ;;
    description: "Primary key"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "ID of payroll cycle. FK for payroll event models"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "ID of entity. FK for entity models"
  }

  dimension: s3_file_id {
    type: string
    sql: ${TABLE}.s3_file_id ;;
    description: ""
  }

  dimension: original_file_s3_key {
    type: string
    sql: ${TABLE}.original_file_s3_key ;;
    description: ""
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Payout package name"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Entity name"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country of contract ID"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of the payout package"
  }

  dimension: payout_type {
    type: string
    sql: ${TABLE}.payout_type ;;
    description: "Payout package type. It could be SALARY of LIABILITIES for payroll cycles"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the payout package"
  }

  dimension: creation_reasons {
    type: string
    sql: ${TABLE}.creation_reasons ;;
    description: "The reasons why the manual payout package was created"
  }

  dimension: creation_reasons_description {
    type: string
    sql: ${TABLE}.creation_reasons_description ;;
    description: "The description of reasons why the manual payout package was created"
  }

  dimension: payer_type {
    type: string
    sql: ${TABLE}.payer_type ;;
    description: "Payer type for net salaries payout packages"
  }

  dimension: informational_status {
    type: string
    sql: ${TABLE}.informational_status ;;
    description: "Define if the package containing requests that are paid by client or by deel, for filter by CFMs"
  }

  dimension: number_of_payout_requests {
    type: number
    sql: ${TABLE}.number_of_payout_requests ;;
    description: "Number of payout request in the payout package"
  }

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    description: "Payout package amount compound by sum of all request amount in the package in local currency"
  }

  dimension: is_completed {
    type: yesno
    sql: ${TABLE}.is_completed ;;
    description: ""
  }

  dimension: is_ocp {
    type: yesno
    sql: ${TABLE}.is_ocp ;;
    description: "Custom boolean field. True if name has OCP substring"
  }

  dimension: has_been_updated {
    type: yesno
    sql: ${TABLE}.has_been_updated ;;
    description: "Boolean indicates whether the payout package was modified after submission"
  }

  dimension: is_automated_flow {
    type: yesno
    sql: ${TABLE}.is_automated_flow ;;
    description: "Boolean indicates whether the payout package was created using automated flow"
  }

  dimension: is_manual_payout_package {
    type: yesno
    sql: ${TABLE}.is_manual_payout_package ;;
    description: "TRUE if the payout package was created and processed manually, rather than through an automated system"
  }

  dimension: is_concerned_by_fx_contracts {
    type: yesno
    sql: ${TABLE}.is_concerned_by_fx_contracts ;;
    description: "TRUE if the payout package contains EOR contracts in a different currency from the local currency (FX contracts)"
  }

  dimension: due_date {
    type: date
    sql: ${TABLE}.due_date ;;
    description: "Payout package payment due date"
  }

  dimension_group: created {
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
    description: "When payout package is created"
  }

  dimension: updated_at {
    type: date_time
    sql: ${TABLE}.updated_at ;;
    description: "When payout package is updated lastly"
  }

  dimension: deleted_at {
    type: date_time
    sql: ${TABLE}.deleted_at ;;
    description: "When payout package is deleted"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_packages {
    type: count_distinct
    sql: ${payout_package_id}  ;;
    description: "Distinct count of payout_package_id"
    drill_fields: [detail*]
  }

#}

}
