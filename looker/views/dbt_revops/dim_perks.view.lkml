view: dim_perks {
  sql_table_name: "DBT_REVOPS"."DIM_PERKS";;

  dimension: profile_id {
    type: string
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: perk_company_name {
      type: string
      sql: ${TABLE}."PERK_COMPANY_NAME" ;;
  }

  dimension: name {
      type: string
      sql: ${TABLE}."NAME" ;;
    }

  dimension: job_title {
      type: string
      sql: ${TABLE}."JOB_TITLE" ;;
    }

  dimension: email {
      type: string
      sql: ${TABLE}."EMAIL" ;;
    }

  dimension_group: event_at {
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
    sql: ${TABLE}."EVENT_AT" ;;
  }
}
