view: inbound_leads_forecast_q4211 {
  sql_table_name: "DBT_MARKETING"."INBOUND_LEADS_FORECAST_Q421"
    ;;

  dimension: date {
    type: string
    sql: ${TABLE}."DATE" ;;
  }

  measure: facebook {
    type: sum
    sql: ${TABLE}."FACEBOOK" ;;
  }

  measure: google {
    type: sum
    sql: ${TABLE}."GOOGLE" ;;
  }

  measure: linkedin {
    type: sum
    sql: ${TABLE}."LINKEDIN" ;;
  }

  measure: longtail {
    type: sum
    sql: ${TABLE}."LONGTAIL" ;;
  }

  measure: partnerships {
    type: sum
    sql: ${TABLE}."PARTNERSHIPS" ;;
  }

  measure: seo {
    type: sum
    sql: ${TABLE}."SEO" ;;
  }
}
