view: dim_organization_onboarding_info {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_organization_onboarding_info
    -- if prod -- analytics.dbt_postgres_rds.dim_organization_onboarding_info
    ;;

  dimension: organization_id {
    type: number
    hidden: yes
    primary_key: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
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

  dimension: days_in_onboarding {
    type: number
    sql: ${TABLE}."DAYS_IN_ONBOARDING" ;;
  }

  dimension: is_signed_up_to_deel {
    type: yesno
    sql: ${TABLE}."IS_SIGNED_UP_TO_DEEL" ;;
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

  dimension: has_company_details_provided {
    type: yesno
    sql: ${TABLE}."HAS_COMPANY_DETAILS_PROVIDED" ;;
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

  dimension: is_first_contract_created {
    type: yesno
    sql: ${TABLE}."IS_FIRST_CONTRACT_CREATED" ;;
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

  dimension: is_payment_method_setup {
    type: yesno
    sql: ${TABLE}."IS_PAYMENT_METHOD_SETUP" ;;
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

  dimension: has_all_onboarding_steps_completed {
    type: yesno
    sql: ${TABLE}."HAS_ALL_ONBOARDING_STEPS_COMPLETED" ;;
  }

  dimension_group: first_payment_at {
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
    sql: CAST(${TABLE}."FIRST_PAYMENT_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: checklist_complete_at {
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
    sql: CAST(${TABLE}."CHECKLIST_COMPLETE_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

}
