view: dim_organization_onboarding_info {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_ORGANIZATION_ONBOARDING_INFO"
    ;;

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: admin_org_link {
    type: string
    sql: ${TABLE}."ADMIN_ORG_LINK" ;;
  }

  dimension_group: company_details_provided_datetime {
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
    sql: CAST(${TABLE}."COMPANY_DETAILS_PROVIDED_DATETIME" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension_group: first_contract_created_datetime {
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
    sql: CAST(${TABLE}."FIRST_CONTRACT_CREATED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension: has_all_onboarding_steps_completed {
    type: yesno
    sql: ${TABLE}."HAS_ALL_ONBOARDING_STEPS_COMPLETED" ;;
  }

  dimension: has_company_details_provided {
    type: yesno
    sql: ${TABLE}."HAS_COMPANY_DETAILS_PROVIDED" ;;
  }

  dimension: is_first_contract_created {
    type: yesno
    sql: ${TABLE}."IS_FIRST_CONTRACT_CREATED" ;;
  }

  dimension: is_payment_method_setup {
    type: yesno
    sql: ${TABLE}."IS_PAYMENT_METHOD_SETUP" ;;
  }

  dimension: is_signed_up_to_deel {
    type: yesno
    sql: ${TABLE}."IS_SIGNED_UP_TO_DEEL" ;;
  }

  dimension_group: latest_step_completed_datetime {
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
    sql: CAST(${TABLE}."LATEST_STEP_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: onboarding_duration_hours {
    type: number
    sql: ${TABLE}."ONBOARDING_DURATION_HOURS" ;;
  }

  dimension: onboarding_manager_account_owner_c {
    type: string
    sql: ${TABLE}."ONBOARDING_MANAGER_ACCOUNT_OWNER_C" ;;
  }

  dimension_group: onboarding_started_datetime {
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
    sql: CAST(${TABLE}."ONBOARDING_STARTED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension: onboarding_status_c {
    type: string
    sql: ${TABLE}."ONBOARDING_STATUS_C" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: payment_method_setup_datetime {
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
    sql: CAST(${TABLE}."PAYMENT_METHOD_SETUP_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: signed_up_to_deel_datetime {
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
    sql: CAST(${TABLE}."SIGNED_UP_TO_DEEL_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension: time_from_onboaring_started_till_now_hours {
    type: number
    sql: ${TABLE}."TIME_FROM_ONBOARING_STARTED_TILL_NOW_HOURS" ;;
  }

}
