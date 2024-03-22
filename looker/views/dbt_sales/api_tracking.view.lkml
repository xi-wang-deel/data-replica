view: api_tracking {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revenue.fact_api_tracking
    -- if prod -- analytics.dbt_revenue.fact_api_tracking
    ;;

  dimension_group: created_at {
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

  dimension: profile_id {
    type: string
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: partner_name {
    type: string
    sql: ${TABLE}."PARTNER_NAME" ;;
  }

  dimension: unique_record_id {
    type: string
    hidden: yes
    sql: ${TABLE}."UNIQUE_RECORD_ID" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: country {
    type: string
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}."JOB_TITLE" ;;
  }

  dimension: action {
    type: string
    sql: ${TABLE}."ACTION" ;;
  }

}
