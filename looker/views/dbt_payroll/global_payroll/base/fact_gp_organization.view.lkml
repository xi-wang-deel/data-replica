view: fact_gp_organization {
  sql_table_name: "DBT_PAYROLL"."FACT_GP_ORGANIZATION" ;;

  dimension_group: first_payroll_cycle_generated {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_PAYROLL_CYCLE_GENERATED_AT" ;;
  }
  dimension_group: first_payroll_cycle_completed {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_PAYROLL_CYCLE_COMPLETED_AT" ;;
  }
  dimension_group: first_payroll_submitted_at {
    type: time
    group_label: "GP Payroll Dimensions"
    description: "Date first payroll submission was made"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_PAYROLL_SUBMITTED_AT" ;;
  }
  dimension_group: gp_msa_uploaded {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."GP_MSA_UPLOADED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: first_started_onboarding_at {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_STARTED_ONBOARDING_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: gp_closed_won_at {
    group_label: "GP Payroll Dimensions"
    description: "Date GP opportunity was closed won"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CLOSED_WON_AT" AS TIMESTAMP_NTZ);;
  }

  dimension_group: first_entity_created_at {
    group_label: "GP Payroll Dimensions"
    description: "Date first GP entity was created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_ENTITY_CREATED_AT" AS TIMESTAMP_NTZ);;
  }

  dimension_group: first_entity_gp_enabled_at {
    group_label: "GP Payroll Dimensions"
    description: "Date first GP entity was gp-enabled"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_ENTITY_GP_ENABLED_AT" AS TIMESTAMP_NTZ);;
  }

  dimension_group: first_gp_contract_created_at {
    group_label: "GP Payroll Dimensions"
    description: "Date first GP contract was created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."FIRST_GP_CONTRACT_CREATED_AT" AS TIMESTAMP_NTZ);;
  }

  dimension_group: first_parallel_payroll_cycle_generated_at {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_PARALLEL_PAYROLL_CYCLE_GENERATED_AT" ;;
  }

  dimension_group: first_parallel_payroll_submitted_at {
    type: time
    group_label: "GP Payroll Dimensions"
    description: "Date first parallel payroll submission was made"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_PARALLEL_PAYROLL_SUBMITTED_AT" ;;
  }

  dimension_group: first_parallel_payroll_approved_at {
    type: time
    group_label: "GP Payroll Dimensions"
    description: "Date first parallel payroll was approved"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_PARALLEL_PAYROLL_APPROVED_AT" ;;
  }

  dimension_group: first_regular_payroll_cycle_generated_at {
    type: time
    group_label: "GP Payroll Dimensions"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_REGULAR_PAYROLL_CYCLE_GENERATED_AT" ;;
  }

  dimension_group: first_regular_payroll_cycle_completed_at {
    type: time
    group_label: "GP Payroll Dimensions"
    description: "Date first regular payroll cycle ended"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_REGULAR_PAYROLL_CYCLE_COMPLETED_AT" ;;
  }

  dimension_group: first_regular_payroll_submitted_at {
    type: time
    group_label: "GP Payroll Dimensions"
    description: "Date first regular payroll submission was made"
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_REGULAR_PAYROLL_SUBMITTED_AT" ;;
  }

  dimension: organization_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: time_to_onboard_client_days {
    type: number
    group_label: "GP Payroll Dimensions"
    description: "Days from Client's First entity created to First Payroll submission date (if missing, use 1st regular cycle end date )"
    sql: ${TABLE}."TIME_TO_ONBOARD_CLIENT_DAYS" ;;
  }

  dimension: days_sf_onboarding_to_first_entity_created {
    type: number
    group_label: "GP Payroll Dimensions"
    description: "Days from Client's Salesforce Onboarding timestamp to First Entity Created"
    sql: ${TABLE}."DAYS_SF_ONBOARDING_TO_FIRST_ENTITY_CREATED" ;;
  }

  dimension: days_first_entity_created_to_first_entity_gp_enabled {
    type: number
    group_label: "GP Payroll Dimensions"
    description: "Days from Client's First Entity Created to First Entity GP-enabled"
    sql: ${TABLE}."DAYS_FIRST_ENTITY_CREATED_TO_FIRST_ENTITY_GP_ENABLED" ;;
  }



  measure: count {
    type: count
    drill_fields: [drill_down_set*]
  }

  set: drill_down_set {
    fields: [
      organization_id,
      dim_organization.company_name,
      dim_organization.admin_org_link,
      first_entity_created_at_date,
      first_entity_gp_enabled_at_date,
      first_parallel_payroll_submitted_at_date,
      first_parallel_payroll_approved_at_date,
      first_regular_payroll_submitted_at_date,
      first_regular_payroll_cycle_completed_at_date,
      time_to_onboard_client_days]
  }
}
