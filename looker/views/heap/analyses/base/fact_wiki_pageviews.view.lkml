view: fact_wiki_pageviews {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_website.fact_wiki_pageviews
    -- if prod -- analytics.dbt_deel_website.fact_wiki_pageviews
    ;;

  dimension: user_id {
    type: string
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: session_id {
    type: string
    sql: ${TABLE}."SESSION_ID" ;;
  }

  dimension: page_path {
    type: string
    sql: ${TABLE}."PAGE_PATH" ;;
  }

  dimension_group: page_viewed {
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
    sql: CAST(${TABLE}."PAGE_VIEWED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: num_page_views {
    type: count
  }

  measure: num_users {
    type: count_distinct
    sql: ${user_id} ;;
  }

  measure: num_sessions {
    type: count_distinct
    sql: ${session_id} ;;
  }

}
