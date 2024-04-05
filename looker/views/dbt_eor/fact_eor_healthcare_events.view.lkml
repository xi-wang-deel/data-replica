view: fact_eor_healthcare_events {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_eor_healthcare_events
    -- if prod -- analytics.dbt_eor.fact_eor_healthcare_events
    ;;

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: employee_selected_health_plan_id {
    type: number
    sql: ${TABLE}."EMPLOYEE_SELECTED_HEALTH_PLAN_ID" ;;
  }

  dimension_group: event_timestamp {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."EVENT_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension: event_type {
    type: string
    sql: ${TABLE}."EVENT_TYPE" ;;
  }

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: last_ingest_month {
    type: date
    sql: max(case when ${event_type} in ('change_of_enrolment','ongoing_enrolment','first_enrolment') then date_trunc('month',CAST(${TABLE}."EVENT_TIMESTAMP" AS TIMESTAMP_NTZ)) end) ;;
    drill_fields: []
  }

  measure: count_enrolled {
    type: count_distinct
    sql: case when ${event_type} in ('change_of_enrolment','ongoing_enrolment','first_enrolment') then ${eor_contract_id} end ;;
    drill_fields: [detail*]
  }

  measure: premium_paid {
    type: sum
    sql: ${TABLE}."PREMIUM_PAID" ;;
    drill_fields: [detail*]
  }

  measure: premium_paid_usd {
    type: sum
    sql: ${TABLE}."PREMIUM_PAID_USD" ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: revenue_premium_share_usd {
    type: sum
    sql: ${TABLE}."REVENUE_PREMIUM_SHARE_USD" ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  ################
  #---  SETS  ---#
  ################

  set: detail {
    fields: [
      eor_contract_id,
      contract.contract_oid,
      contract.admin_dash_link,
      contract.status,
      eor_contracts.employment_country,
      organization.company_name,
      eor_contracts.actual_start_date,
      employee_selected_health_plan_id,
      event_type,
      event_timestamp_month,
      premium_paid_usd
    ]
  }

}
