view: fact_eor_time_offs {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_eor_time_offs
    -- if prod -- analytics.dbt_eor.fact_eor_time_offs
    ;;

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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: days_used {
    type: number
    sql: ${TABLE}."DAYS_USED" ;;
  }

  dimension: days_used_end_year {
    type: number
    sql: ${TABLE}."DAYS_USED_END_YEAR" ;;
  }

  dimension: days_used_start_year {
    type: number
    sql: ${TABLE}."DAYS_USED_START_YEAR" ;;
  }

  dimension: denial_reason {
    type: string
    sql: ${TABLE}."DENIAL_REASON" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension_group: end {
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
    sql: CAST(${TABLE}."END_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: eor_time_off_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."EOR_TIME_OFF_ID" ;;
  }

  dimension: is_end_date_half_day {
    type: yesno
    sql: ${TABLE}."IS_END_DATE_HALF_DAY" ;;
  }

  dimension: is_start_date_half_day {
    type: yesno
    sql: ${TABLE}."IS_START_DATE_HALF_DAY" ;;
  }

  dimension: reason {
    type: string
    sql: ${TABLE}."REASON" ;;
  }

  dimension_group: requested {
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
    sql: CAST(${TABLE}."REQUESTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: requester {
    type: number
    sql: ${TABLE}."REQUESTER" ;;
  }

  dimension_group: reviewed {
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
    sql: CAST(${TABLE}."REVIEWED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: reviewer {
    type: number
    sql: ${TABLE}."REVIEWER" ;;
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
    sql: CAST(${TABLE}."START_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  ############
  # MEASURES #
  ############

  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_days_used {
    type: sum
    sql: ${days_used} ;;
    drill_fields: [eor_time_off_id, eor_contract_id, requested_date, type, description, reason, total_number_of_requests, days_used, total_days_used]
  }

  measure: total_number_of_requests {
    type: count_distinct
    sql: ${eor_time_off_id} ;;
    drill_fields: [eor_time_off_id, eor_contract_id, requested_date, type, description, reason, status, days_used, total_days_used]
  }
}
