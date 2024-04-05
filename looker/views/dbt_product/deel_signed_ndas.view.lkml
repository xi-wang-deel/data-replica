view: deel_signed_ndas {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.deel_signed_ndas
    -- if prod -- analytics.dbt_product.deel_signed_ndas
    ;;

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}."HRIS_PROFILE_ID" ;;
  }

  dimension: custom_document_name {
    type: string
    sql: ${TABLE}."CUSTOM_DOCUMENT_NAME" ;;
  }

  dimension_group: custom_document_submitted {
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
    sql: CAST(${TABLE}."CUSTOM_DOCUMENT_SUBMITTED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: full_name {
    type: string
    sql: ${TABLE}."FULL_NAME" ;;
  }


  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: worker_email {
    type: string
    sql: ${TABLE}."WORKER_EMAIL" ;;
  }

  dimension: worker_number {
    type: string
    sql: ${TABLE}."WORKER_NUMBER" ;;
  }

  dimension: worker_type {
    type: string
    sql: ${TABLE}."WORKER_TYPE" ;;
  }

  dimension: worker_work_email {
    type: string
    sql: ${TABLE}."WORKER_WORK_EMAIL" ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: [full_name, custom_document_name]
  }
}
