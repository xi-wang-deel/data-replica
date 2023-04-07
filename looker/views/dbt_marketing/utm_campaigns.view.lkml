view: utm_campaigns {
  sql_table_name: "DBT_MARKETING"."UTM_CAMPAIGNS"
    ;;

  dimension: surrogate_campaign_id {
    type: string
    sql: ${TABLE}."SURROGATE_CAMPAIGN_ID" ;;
  }

  dimension: utm_campaign {
    type: string
    sql: ${TABLE}."UTM_CAMPAIGN" ;;
  }

  dimension: utm_content {
    type: string
    sql: ${TABLE}."UTM_CONTENT" ;;
  }

  dimension: utm_medium {
    type: string
    sql: ${TABLE}."UTM_MEDIUM" ;;
  }

  dimension: utm_source {
    type: string
    sql: ${TABLE}."UTM_SOURCE" ;;
  }

  dimension: utm_term {
    type: string
    sql: ${TABLE}."UTM_TERM" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
