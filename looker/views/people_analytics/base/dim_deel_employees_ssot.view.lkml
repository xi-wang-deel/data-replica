view: dim_deel_employees_ssot {
  sql_table_name: "DBT_EMPLOYEES"."DIM_DEEL_EMPLOYEES_SSOT" ;;

  dimension: ats_req_number {
    type: string
    sql: ${TABLE}."ATS_REQ_NUMBER" ;;
  }
  dimension: base_compensation {
    type: number
    sql: ${TABLE}."BASE_COMPENSATION" ;;
  }
  dimension: birthday {
    type: string
    sql: ${TABLE}."BIRTHDAY" ;;
  }
  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }
  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }
  dimension: commission_pct_split {
    type: string
    sql: ${TABLE}."COMMISSION_PCT_SPLIT" ;;
  }
  dimension_group: completion {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."COMPLETION_DATE" AS TIMESTAMP_NTZ) ;;
  }
  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }
  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }
  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }
  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }
  dimension_group: date_of_birth {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE_OF_BIRTH" ;;
  }
  dimension: duties {
    type: string
    sql: ${TABLE}."DUTIES" ;;
  }
    dimension: department {
    type: string
    sql: ${TABLE}."DEPARTMENT" ;;
  }
  dimension: eeo_reporting_classification {
    type: string
    sql: ${TABLE}."EEO_REPORTING_CLASSIFICATION" ;;
  }
  dimension: eligible_for_rehire {
    type: string
    sql: ${TABLE}."ELIGIBLE_FOR_REHIRE" ;;
  }
  dimension: ethnicity {
    type: string
    sql: ${TABLE}."ETHNICITY" ;;
  }
  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }
  dimension: full_address {
    type: string
    sql: ${TABLE}."FULL_ADDRESS" ;;
  }
  dimension: gender {
    type: string
    sql: ${TABLE}."GENDER" ;;
  }
  dimension: hris_employment_id {
    type: string
    sql: ${TABLE}."HRIS_EMPLOYMENT_ID" ;;
  }
  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}."HRIS_PROFILE_ID" ;;
  }
  dimension: invite_email {
    type: string
    sql: ${TABLE}."INVITE_EMAIL" ;;
  }
  dimension: is_manager {
    type: string
    sql: ${TABLE}."IS_MANAGER" ;;
  }
  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }
  dimension: language {
    type: string
    sql: ${TABLE}."LANGUAGE" ;;
  }
  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }
  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }
  dimension: legal_first_name {
    type: string
    sql: ${TABLE}."LEGAL_FIRST_NAME" ;;
  }
  dimension: legal_last_name {
    type: string
    sql: ${TABLE}."LEGAL_LAST_NAME" ;;
  }
  dimension: legal_middle_name {
    type: string
    sql: ${TABLE}."LEGAL_MIDDLE_NAME" ;;
  }
  dimension: location {
    type: string
    sql: ${TABLE}."LOCATION" ;;
  }
  dimension: manager {
    type: string
    sql: ${TABLE}."MANAGER" ;;
  }
  dimension: manager_email {
    type: string
    sql: ${TABLE}."MANAGER_EMAIL" ;;
  }
  dimension: manager_worker_id {
    type: string
    sql: ${TABLE}."MANAGER_WORKER_ID" ;;
  }
  dimension: middle_name {
    type: string
    sql: ${TABLE}."MIDDLE_NAME" ;;
  }
  dimension: offer_accepted_date {
    type: string
    sql: ${TABLE}."OFFER_ACCEPTED_DATE" ;;
  }
  dimension: on_target_commision {
    type: string
    sql: ${TABLE}."ON_TARGET_COMMISION" ;;
  }
  dimension: options_holder_type {
    type: string
    sql: ${TABLE}."OPTIONS_HOLDER_TYPE" ;;
  }
  dimension: original_start_date {
    type: string
    sql: ${TABLE}."ORIGINAL_START_DATE" ;;
  }
  dimension: ote_compensation {
    type: string
    sql: ${TABLE}."OTE_COMPENSATION" ;;
  }
  dimension: overtime_exemption {
    type: string
    sql: ${TABLE}."OVERTIME_EXEMPTION" ;;
  }
  dimension: passport_number {
    type: string
    sql: ${TABLE}."PASSPORT_NUMBER" ;;
  }
  dimension: personal_email {
    type: string
    sql: ${TABLE}."PERSONAL_EMAIL" ;;
  }
  dimension: phone_number {
    type: string
    sql: ${TABLE}."PHONE_NUMBER" ;;
  }
  dimension: preferred_name {
    type: string
    sql: ${TABLE}."PREFERRED_NAME" ;;
  }
  dimension: referred_by {
    type: string
    sql: ${TABLE}."REFERRED_BY" ;;
  }
  dimension: sales_product_line {
    type: string
    sql: ${TABLE}."SALES_PRODUCT_LINE" ;;
  }
  dimension: sales_region {
    type: string
    sql: ${TABLE}."SALES_REGION" ;;
  }
  dimension: sales_segment {
    type: string
    sql: ${TABLE}."SALES_SEGMENT" ;;
  }
  dimension: sales_team {
    type: string
    sql: ${TABLE}."SALES_TEAM" ;;
  }
  dimension: seniority_level {
    type: string
    sql: ${TABLE}."SENIORITY_LEVEL" ;;
  }
  dimension: severance_amount {
    type: number
    sql: ${TABLE}."SEVERANCE_AMOUNT" ;;
  }
  dimension: source_ats {
    type: string
    sql: ${TABLE}."SOURCE_ATS" ;;
  }
  dimension: ssn {
    type: string
    sql: ${TABLE}."SSN" ;;
  }
  dimension_group: start_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."START_DATE" ;;
  }
  dimension: state_province {
    type: string
    sql: ${TABLE}."STATE_PROVINCE" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }
  dimension: street {
    type: string
    sql: ${TABLE}."STREET" ;;
  }
  dimension: target_annual_bonus {
    type: string
    sql: ${TABLE}."TARGET_ANNUAL_BONUS" ;;
  }
  dimension: target_annual_bonus_pct {
    type: string
    sql: ${TABLE}."TARGET_ANNUAL_BONUS_PCT" ;;
  }
  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }
    dimension: team_name {
    type: number
    sql: ${TABLE}."TEAM_NAME" ;;
  }
  dimension: teams {
    type: string
    sql: ${TABLE}."TEAMS" ;;
  }
  dimension: is_termination_addressable {
    type: yesno
    sql: ${TABLE}."IS_TERMINATION_ADDRESSABLE" ;;
  }
  dimension: termination_reason {
    type: string
    sql: ${TABLE}."TERMINATION_REASON" ;;
  }
  dimension_group: termination_end_date {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TERMINATION_END_DATE" ;;
  }
  dimension: timezone {
    type: string
    sql: ${TABLE}."TIMEZONE" ;;
  }
  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }
  dimension: weekly_hours {
    type: string
    sql: ${TABLE}."WEEKLY_HOURS" ;;
  }
  dimension: work_email {
    type: string
    sql: ${TABLE}."WORK_EMAIL" ;;
  }
  dimension: worker_id {
    type: number
    sql: ${TABLE}."WORKER_ID" ;;
  }
  dimension: year_end_compensation_increase_pct {
    type: string
    sql: ${TABLE}."YEAR_END_COMPENSATION_INCREASE_PCT" ;;
  }
  measure: count {
    type: count
    drill_fields: [detail*]
  }

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
	legal_first_name,
	legal_middle_name,
	first_name,
	legal_entity_name,
	preferred_name,
	legal_last_name,
	middle_name,
	last_name
	]
  }

}
