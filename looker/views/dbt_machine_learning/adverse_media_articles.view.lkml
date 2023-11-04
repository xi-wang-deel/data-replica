view: adverse_media_articles {
  sql_table_name: "DBT_MACHINE_LEARNING"."ADVERSE_MEDIA_ARTICLES" ;;
  
  dimension: adverse_media_words {
    type: string
    sql: ${TABLE}."ADVERSE_MEDIA_WORDS" ;;
  }
  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }
  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: publish_date {
    type: string
    sql: ${TABLE}."PUBLISH_DATE" ;;
  }
  # dimension_group: saved {
  #   type: time
  #   timeframes: [raw, time, date, week, month, quarter, year]
  #   sql: ${TABLE}."SAVED_AT" ;;
  # }
  dimension: score {
    type: number
    sql: ${TABLE}."SCORE" ;;
  }
  dimension: sentiment {
    type: string
    sql: ${TABLE}."SENTIMENT" ;;
  }
  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }
  dimension: url {
    type: string
    sql: ${TABLE}."URL" ;;
  }
  dimension: saved_at_date {
    type: string
    sql: date(${TABLE}.saved_at) ;;
  }
  # Goes 1 week back from saved_at and returns the monthly week in date format.
  # Represents the week for which the pipeline has ran.
  dimension: run_for_week {
    type: string
    sql: CONCAT(
        'Week ',
        CAST(
          (DATE_PART(WEEK, DATE_TRUNC(WEEK, DATEADD(DAY, -7, ${TABLE}.saved_at))) - DATE_PART(WEEK, DATE_TRUNC(MONTH, DATEADD(DAY, -7, ${TABLE}.saved_at))) + 1)
        AS STRING),
        ' ',
        TO_VARCHAR(DATEADD(DAY, -7, ${TABLE}.saved_at), 'Mon YYYY')
    ) ;;
  }
  measure: count {
    type: count
    drill_fields: [organization_id, company_name, publish_date, adverse_media_words, sentiment, score, title, description, url]
  }
}
