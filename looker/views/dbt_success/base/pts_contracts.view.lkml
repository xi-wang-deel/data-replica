view: pts_contracts {
  sql_table_name: "DBT_SUCCESS"."PTS_CONTRACTS"
    ;;

  dimension: pts_contracts_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."PTS_CONTRACTS_ID" ;;
  }

  dimension: contract_id {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_type {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contract_type_group {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }

  dimension: eors_first_pay_cycle {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}."EORS_FIRST_PAY_CYCLE" ;;
  }

  dimension: ics_first_pay_cycle {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}."ICS_FIRST_PAY_CYCLE" ;;
  }

  dimension: shield_first_pay_cycle {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}."SHIELD_FIRST_PAY_CYCLE" ;;
  }

  dimension: hris_first_pay_cycle {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}."HRIS_FIRST_PAY_CYCLE" ;;
  }

  dimension: is_active_on_target_date {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_ACTIVE_ON_TARGET_DATE" ;;
  }

  dimension: is_pts_complete {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_PTS_COMPLETE" ;;
  }

  dimension: is_shielded {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_SHIELDED" ;;
  }

  dimension: organization_id {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: pts_target_active_contracts {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}."PTS_TARGET_ACTIVE_CONTRACTS" ;;
  }

  dimension_group: pts_target_first_payment {
    group_label: "Organization Dimensions"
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
    sql: ${TABLE}."PTS_TARGET_FIRST_PAYMENT_DATE" ;;
  }

  measure: count {
    type: count
    value_format: "0"
  }

  measure: count_unique_orgs {
    type: count_distinct
    sql: ${organization_id} ;;
    link: {label: "Organization Details"  url: "{{ organization_level_details._link }}"}
  }

  measure: count_pts_contracts_complete {
    description: "Count of contracts that were both active on and paid for by the organizations target first payment date."
    type: count
    value_format: "0"
    filters: [is_pts_complete: "Yes"]
    link: {label: "Organization Details"  url: "{{ organization_level_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_level_details._link }}"}
  }

  measure: sum_pts_target_active_contracts {
    description: "Sum of PTS Target Active Contracts per organization."
    type: sum_distinct
    value_format: "0"
    sql_distinct_key: ${organization_id} ;;
    sql: ${pts_target_active_contracts} ;;
    link: {label: "Organization Details"  url: "{{ organization_level_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_level_details._link }}"}
  }

  measure: pct_pts_complete {
    description: "Percent of completion for PTS target. [Count PTS Contracts Complete / Sum PTS Target Active Contracts]"
    type: number
    value_format: "00.0%"
    sql: ${count_pts_contracts_complete} / nullif(${sum_pts_target_active_contracts}, 0) ;;
    link: {label: "Organization Details"  url: "{{ organization_level_details._link }}"}
    link: {label: "Contract Details"      url: "{{ contract_level_details._link }}"}
  }

measure: organization_level_details {
  drill_fields: [organization_level_details*]
  hidden:yes
  sql: 1=1 ;;
}

measure: contract_level_details {
  drill_fields: [contract_level_details*]
  hidden:yes
  sql: 1=1 ;;
}

# Drill sets
set: organization_level_details {
  fields: [
    organization_id,
    organization.company_name,
    organization.sf_onboarding_manager_name,
    sum_pts_target_active_contracts,
    count_pts_contracts_complete,
    pct_pts_complete
  ]
}

set: contract_level_details {
  fields: [
    organization_id,
    organization.company_name,
    organization.sf_onboarding_manager_name,
    contract_id,
    contract_type_group,
    is_pts_complete
  ]
}







}
