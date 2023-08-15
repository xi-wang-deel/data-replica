view: dim_gp_employments {
  sql_table_name: "DBT_PRODUCT"."DIM_GP_EMPLOYMENTS"
    ;;

  dimension: actual_contract_status {
    type: string
    sql: ${TABLE}."ACTUAL_CONTRACT_STATUS" ;;
  }

  dimension: registration_lead_time {
    type: string
    sql: ${TABLE}."REGISTRATION_LEAD_TIME" ;;
  }

  dimension: is_registered_by_icp {
    type: yesno
    sql: ${TABLE}."IS_REGISTERED_BY_ICP" ;;
  }

  dimension_group: onboarding_due_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ONBOARDING_DUE_DATE" ;;
  }

  dimension_group: onboarding_completed_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ONBOARDING_COMPLETED_AT" ;;
  }

  dimension: client_team_id {
    type: number
    sql: ${TABLE}."CLIENT_TEAM_ID" ;;
  }

  dimension: contractor_profile_id {
    type: string
    description: "Employee`s profile ID"
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension_group: contract_created_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CONTRACT_CREATED_AT" ;;
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}."CONTRACT_STATUS" ;;
  }

  dimension: employment_id {
    type: string
    sql: ${TABLE}."EMPLOYMENT_ID" ;;
  }

  dimension: employee_number {
    type: string
    sql: ${TABLE}."EMPLOYEE_NUMBER" ;;
  }

  dimension_group: first_cycle_generated_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_CYCLE_GENERATED_START_DATE" ;;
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

  dimension_group: last_cycle_generated_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LAST_CYCLE_GENERATED_START_DATE" ;;
  }

  dimension_group: leaver_cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LEAVER_CYCLE_START_DATE" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension: is_onboarded {
    type: yesno
    sql: coalesce(${contract_status} in ('in_progress', 'completed', 'scheduled'), false) ;;
  }

  dimension: is_late_onboarding {
    type: yesno
    sql: coalesce(${onboarding_completed_at_date} > ${onboarding_due_date_date}, false) as is_late ;;
  }

  dimension_group: starter_cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."STARTER_CYCLE_START_DATE" ;;
  }

  dimension_group: completion_date {
    type: time
    description: "End date of GP employee's contract"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."COMPLETION_DATE" ;;
  }

  measure: count {
    type: count
    drill_fields: [employment_drill_fields*]
  }

  measure: count_registered {
    type: count
    filters: [is_registered_by_icp: "yes"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_onboarded {
    type: count
    filters: [is_onboarded: "yes"]
    drill_fields: [employment_drill_fields*]
  }

  measure: count_late_onboardings {
    type: count
    filters: [is_late_onboarding: "yes"]
    drill_fields: [employment_drill_fields*]
  }

  set: employment_drill_fields {
    fields: [dim_gp_entities.legal_entity_name, dim_gp_entities.country_code, name, contract_status, is_onboarded, onboarding_due_date_date, onboarding_completed_at_date]
  }
}
