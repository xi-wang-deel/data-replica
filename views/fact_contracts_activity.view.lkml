view: fact_contracts_activity {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_CONTRACTS_ACTIVITY"
    ;;

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK" ;;
  }

  dimension: client_country {
    type: string
    sql: ${TABLE}."CLIENT_COUNTRY" ;;
  }

  dimension: client_email {
    type: string
    sql: ${TABLE}."CLIENT_EMAIL" ;;
  }

  dimension: client_last_organization_id {
    type: number
    sql: ${TABLE}."CLIENT_LAST_ORGANIZATION_ID" ;;
  }

  dimension: client_name {
    type: string
    sql: ${TABLE}."CLIENT_NAME" ;;
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension_group: completed {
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
    sql: ${TABLE}."COMPLETED_DATE" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}."CONTRACT_STATUS" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contractor_country {
    type: string
    sql: ${TABLE}."CONTRACTOR_COUNTRY" ;;
  }

  dimension: contractor_email {
    type: string
    sql: ${TABLE}."CONTRACTOR_EMAIL" ;;
  }

  dimension: contractor_name {
    type: string
    sql: ${TABLE}."CONTRACTOR_NAME" ;;
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension_group: date {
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
    sql: ${TABLE}."DATE" ;;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: employment_state {
    type: string
    sql: ${TABLE}."EMPLOYMENT_STATE" ;;
  }

  dimension: eor_active_type {
    type: string
    sql: ${TABLE}."EOR_ACTIVE_TYPE" ;;
  }

  dimension: eor_legal_name {
    type: string
    sql: ${TABLE}."EOR_LEGAL_NAME" ;;
  }

  dimension: eor_name {
    type: string
    sql: ${TABLE}."EOR_NAME" ;;
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}."EOR_TYPE" ;;
  }

  dimension: hiring_country {
    type: string
    sql: ${TABLE}."HIRING_COUNTRY" ;;
  }

  dimension: is_activated_or_deactivated {
    type: string
    sql: ${TABLE}."IS_ACTIVATED_OR_DEACTIVATED" ;;
  }

  dimension: is_end_of_quarter_or_now {
    type: number
    sql: ${TABLE}."IS_END_OF_QUARTER_OR_NOW" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension: is_msa {
    type: yesno
    sql: ${TABLE}."IS_MSA" ;;
  }

  dimension: is_new_contract {
    type: yesno
    sql: ${TABLE}."IS_NEW_CONTRACT" ;;
  }

  dimension: is_payroll_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ACTIVE" ;;
  }

  dimension: is_shielded {
    type: yesno
    sql: ${TABLE}."IS_SHIELDED" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: job_title_name {
    type: string
    sql: ${TABLE}."JOB_TITLE_NAME" ;;
  }

  dimension_group: next {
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
    sql: ${TABLE}."NEXT_DATE" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: previous {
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
    sql: ${TABLE}."PREVIOUS_DATE" ;;
  }

  dimension_group: start {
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
    sql: ${TABLE}."START_DATE" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      job_title_name,
      company_name,
      client_name,
      eor_name,
      eor_legal_name,
      contractor_name
    ]
  }
}
