view: ic_health_insurance {
  sql_table_name:
   -- if dev -- dev_analytics.contracts.ic_health_insurance
   -- if prod -- analytics.contracts.ic_health_insurance
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:12/24/24;;
## Updated date:12/24/24;;
## Description:'This view stores information on the IC Health insurance feature. The granularity is on the health insurance enrollment level.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: health_insurance_enrollment_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.health_insurance_enrollment_id ;;
    description: "PK of the table"
    group_label: "IDs"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public id"
    group_label: "IDs"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "The contract id of the employee that is subscribed to the plan"
    group_label: "IDs"
  }

  dimension: plan_id {
    type: number
    sql: ${TABLE}.plan_id ;;
    description: "External plan id from the insurance provider"
    group_label: "IDs"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "The hris profile id of the employee that is subscribed to the plan"
    group_label: "IDs"
  }

  dimension: group_id {
    type: number
    sql: ${TABLE}.group_id ;;
    description: "External group id from the insurance provider"
    group_label: "IDs"
  }

  dimension: external_member_id {
    type: number
    sql: ${TABLE}.external_member_id ;;
    description: "External member id from the insurance provider"
    group_label: "IDs"
  }

  dimension: number_of_dependents {
    type: number
    sql: ${TABLE}.number_of_dependents ;;
    description: "The number of dependents that the main person has for the given health insurance"
    group_label: "IC Health Insurance Info"
  }

  dimension: total_invoice_amount_in_usd {
    type: number
    sql: ${TABLE}.total_invoice_amount_in_usd ;;
    description: "The inovice amount in USD for the given health insurance. If there are multiple line items assoicated with the given health insurance, these are summed."
    group_label: "IC Health Insurance Info"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "The status of the enrollment, should be updated according to the insurance provider status"
    group_label: "IC Health Insurance Info"
  }

  dimension: enrollment_type {
    type: string
    sql: ${TABLE}.enrollment_type ;;
    description: "The type of enrollment"
    group_label: "IC Health Insurance Info"
  }

  dimension: plan_type {
    type: string
    sql: ${TABLE}.plan_type ;;
    description: "Type of the health insurance plan. (standard, premium etc)"
    group_label: "IC Health Insurance Info"
  }

  dimension: price_when_subscribed {
    type: number
    sql: ${TABLE}.price_when_subscribed ;;
    description: "The price of the plan when the employee subscribed"
    group_label: "IC Health Insurance Info"
  }

  dimension: is_worldwide {
    type: yesno
    sql: ${TABLE}.is_worldwide ;;
    description: "Indicates true if the extended coverage toggle is turned on"
    group_label: "IC Health Insurance Info"
  }

  dimension: next_invoicing_date {
    type: date
    sql: ${TABLE}.next_invoicing_date ;;
    description: "Date when the next invoicing should happen"
    group_label: "IC Health Insurance Info"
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
    description: "The date when the enrollment started"
    group_label: "IC Health Insurance Info"
  }

  dimension_group: created_at {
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
    description: "Timestamp when the record is created"
    group_label: "IC Health Insurance Info"
  }

  dimension_group: updated_at {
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
    description: "Timestamp when the record is updated"
    group_label: "IC Health Insurance Info"
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_health_insurance_enrollements {
    type: count_distinct
    sql: ${health_insurance_enrollment_id} ;;
    description: "Number of unique health insurane enrollements"
  }

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    description: "Number of unique contracts"
  }

  measure: count_hris_profile_ids {
    type: count_distinct
    sql: ${contract_id} ;;
    description: "Number of unique HRIS Profiles"
  }

  measure: Total_number_of_dependents {
    type: sum
    sql: ${number_of_dependents} ;;
    description: "Number of depenedents for the given health insurance"
  }
#}

}
