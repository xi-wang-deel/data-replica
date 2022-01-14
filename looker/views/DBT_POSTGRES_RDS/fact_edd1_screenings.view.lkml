view: fact_edd1_screenings {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_EDD1_SCREENINGS"
    ;;

  dimension: comment {
    type: string
    sql: ${TABLE}."COMMENT" ;;
  }

  dimension: company_linkedin_url {
    type: string
    sql: ${TABLE}."COMPANY_LINKEDIN_URL" ;;
  }

  dimension: company_website_url {
    type: string
    sql: ${TABLE}."COMPANY_WEBSITE_URL" ;;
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

  dimension: creator_id {
    type: number
    sql: ${TABLE}."CREATOR_ID" ;;
  }

  dimension: personal_linkedin_url {
    type: string
    sql: ${TABLE}."PERSONAL_LINKEDIN_URL" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: screening_id {
    type: number
    sql: ${TABLE}."SCREENING_ID" ;;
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

  measure: count {
    type: count
    drill_fields: []
  }
}
