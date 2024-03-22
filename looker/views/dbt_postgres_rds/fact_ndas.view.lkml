view: fact_ndas {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_ndas
    -- if prod -- analytics.dbt_postgres_rds.fact_ndas
    ;;

  dimension: client_signature {
    type: string
    sql: ${TABLE}."CLIENT_SIGNATURE" ;;
  }

  dimension_group: client_signed {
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
    sql: CAST(${TABLE}."CLIENT_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contractor_signature {
    type: string
    sql: ${TABLE}."CONTRACTOR_SIGNATURE" ;;
  }

  dimension_group: contractor_signed {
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
    sql: CAST(${TABLE}."CONTRACTOR_SIGNED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: document_filename {
    type: string
    sql: ${TABLE}."DOCUMENT_FILENAME" ;;
  }

  dimension: document_key {
    type: string
    sql: ${TABLE}."DOCUMENT_KEY" ;;
  }

  dimension: is_custom {
    type: yesno
    sql: ${TABLE}."IS_CUSTOM" ;;
  }

  dimension_group: last_reminded_to_sign {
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
    sql: CAST(${TABLE}."LAST_REMINDED_TO_SIGN_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: nda_id {
    primary_key: yes
    label: "NDA ID"
    type: number
    sql: ${TABLE}."NDA_ID" ;;
  }

  dimension_group: rejected {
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
    sql: CAST(${TABLE}."REJECTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}."REJECTION_REASON" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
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

  measure: count_distinct_ndas {
    label: "Count Distinct NDAs"
    type: count_distinct
    sql: ${nda_id} ;;
    drill_fields: [nda_id, created_date, status, client_signed_date, contractor_signed_date]
  }
}
