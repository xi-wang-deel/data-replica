view: dim_deel_employment_employments {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.dim_payroll_employments
    -- if prod -- analytics.dbt_payroll.dim_payroll_employments
    ;;


  dimension: is_active_now {
    type: string
    sql: ${TABLE}."IS_ACTIVE_NOW" ;;
  }
  dimension: client_team_id {
    type: number
    sql: ${TABLE}."CLIENT_TEAM_ID" ;;
  }
  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }
  dimension: contract_status {
    type: string
    sql: ${TABLE}."CONTRACT_STATUS" ;;
  }
  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }
  dimension_group: eor_expected_pay {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."EOR_EXPECTED_PAY_DATE" AS TIMESTAMP_NTZ) ;;
  }
  dimension: eor_pay_day {
    label: "eor pay day"
    type: number
    sql: ${TABLE}."EOR_PAY_DAY" ;;
  }
  dimension: employment_id {
    type: string
    sql: ${TABLE}."EMPLOYMENT_ID" ;;
  }
  dimension_group: first_cycle_start_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_CYCLE_START_DATE" ;;
  }
  dimension_group: last_payment_at {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LAST_PAYMENT_AT" ;;
  }
  dimension_group: registered_by_icp_date {
    type: time
    timeframes: [date, week, month, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."REGISTERED_BY_ICP_DATE" ;;
  }
  dimension: gp_contract_id {
    type: number
    sql: ${TABLE}."GP_CONTRACT_ID" ;;
  }
  dimension: is_migrated_from_previous_payroll_provider {
    type: yesno
    sql: ${TABLE}."IS_MIGRATED_FROM_PREVIOUS_PAYROLL_PROVIDER" ;;
  }
  dimension: is_payroll_entity_setting_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }
  dimension: is_registered_by_icp {
    type: yesno
    sql: ${TABLE}."IS_REGISTERED_BY_ICP" ;;
  }

  dimension: is_onboarding_integrated_api {
    type: yesno
    description: "Boolean flag to identify if the onboarding integration between ICP system and payroll system was done by API/bot"
    sql: ${TABLE}."IS_ONBOARDING_INTEGRATED_API" ;;
  }

  dimension_group: last_cycle_start_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LAST_CYCLE_START_DATE" ;;
  }
  dimension_group: leaver_cycle_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LEAVER_CYCLE_START_DATE" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }
  dimension_group: starter_cycle_start {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."STARTER_CYCLE_START_DATE" ;;
  }

 #####################
  #       MEASURES    #
  #####################
  measure: count {
    type: count
  }
  measure: count_contract_oid {
    type: count_distinct
    description: "Count distinct of contract_oid"
    sql: ${contract_oid} ;;
  }
  measure: max_last_payment_at {
    type: date
    sql:  max(${last_payment_at_raw});;
  }
  measure: min_last_payment_at {
    type: date
    sql:  min(${last_payment_at_raw});;
  }
}
