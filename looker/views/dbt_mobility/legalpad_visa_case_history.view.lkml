view: legalpad_visa_case_history {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.legalpad_visa_case_history
        -- if prod -- analytics.dbt_mobility.legalpad_visa_case_history
    ;;

  dimension: _fivetran_deleted {
    type: yesno
    sql: ${TABLE}."_FIVETRAN_DELETED" ;;
  }

  dimension_group: _fivetran_synced {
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
    sql: CAST(${TABLE}."_FIVETRAN_SYNCED" AS TIMESTAMP_NTZ) ;;
  }

  dimension: account_executive {
    type: string
    sql: ${TABLE}."ACCOUNT_EXECUTIVE" ;;
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: beneficiary_applicant {
    type: string
    sql: ${TABLE}."BENEFICIARY_APPLICANT" ;;
  }

  dimension: beneficiary_applicant_id {
    type: string
    sql: ${TABLE}."BENEFICIARY_APPLICANT_ID" ;;
  }

  dimension_group: case_closed_timestamp {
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
    sql: ${TABLE}."CASE_CLOSED_TIMESTAMP" ;;
  }

  dimension: case_number {
    type: string
    sql: ${TABLE}."CASE_NUMBER" ;;
  }

  dimension_group: case_opened_timestamp {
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
    sql: ${TABLE}."CASE_OPENED_TIMESTAMP" ;;
  }

  dimension: case_owner {
    type: string
    sql: ${TABLE}."CASE_OWNER" ;;
  }

  dimension: case_snapshot_record_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."CASE_SNAPSHOT_RECORD_ID" ;;
  }

  dimension: case_stage {
    type: string
    sql: ${TABLE}."CASE_STAGE" ;;
  }

  dimension: case_status {
    type: string
    sql: ${TABLE}."CASE_STATUS" ;;
  }

  dimension: case_subject {
    type: string
    sql: ${TABLE}."CASE_SUBJECT" ;;
  }

  dimension: case_substage {
    type: string
    sql: ${TABLE}."CASE_SUBSTAGE" ;;
  }

  dimension: collaborating_is {
    type: string
    sql: ${TABLE}."COLLABORATING_IS" ;;
  }

  dimension: contact_id {
    type: string
    sql: ${TABLE}."CONTACT_ID" ;;
  }

  dimension: contact_name {
    type: string
    sql: ${TABLE}."CONTACT_NAME" ;;
  }

  dimension: created_by_id {
    type: string
    sql: ${TABLE}."CREATED_BY_ID" ;;
  }

  dimension: engaged_attorney {
    type: string
    sql: ${TABLE}."ENGAGED_ATTORNEY" ;;
  }

  dimension: is_deleted {
    type: yesno
    sql: ${TABLE}."IS_DELETED" ;;
  }

  dimension_group: last_action {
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
    sql: ${TABLE}."LAST_ACTION_DATE" ;;
  }

  dimension: last_modified_by_id {
    type: string
    sql: ${TABLE}."LAST_MODIFIED_BY_ID" ;;
  }

  dimension_group: last_modified {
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
    sql: ${TABLE}."LAST_MODIFIED_DATE" ;;
  }

  dimension: opportunity_name {
    type: string
    sql: ${TABLE}."OPPORTUNITY_NAME" ;;
  }

  dimension: priority {
    type: string
    sql: ${TABLE}."PRIORITY" ;;
  }

  dimension_group: projected_ship_date {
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
    sql: ${TABLE}."PROJECTED_SHIP_DATE" ;;
  }

  dimension: sf_case_id {
    type: string
    sql: ${TABLE}."SF_CASE_ID" ;;
  }

  dimension_group: snapshot_created {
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
    sql: ${TABLE}."SNAPSHOT_CREATED_DATE" ;;
  }

  dimension: snapshot_name {
    type: string
    sql: ${TABLE}."SNAPSHOT_NAME" ;;
  }

  dimension: is_first_day_of_month {
    type: yesno
    sql: ${TABLE}."IS_FIRST_DAY_OF_MONTH" ;;
  }

  dimension: is_active_case {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE_CASE" ;;
  }

  measure: count {
    type: count
    drill_fields: [snapshot_name, opportunity_name, account_name, contact_name]
  }

  measure: count_distinct_cases {
    type: count_distinct
    sql: ${sf_case_id} ;;
    drill_fields: [snapshot_name, opportunity_name, account_name, contact_name]
  }

  measure: count_distinct_owners {
    type: count_distinct
    sql: ${case_owner} ;;
    drill_fields: [snapshot_name, opportunity_name, account_name, contact_name]
  }

  measure: active_cases_per_owner_rate {
    type: number
    value_format: "0.#"
    sql: ${count_distinct_cases} / ${count_distinct_owners} ;;
    drill_fields: [snapshot_name, opportunity_name, account_name, contact_name]
  }
}
