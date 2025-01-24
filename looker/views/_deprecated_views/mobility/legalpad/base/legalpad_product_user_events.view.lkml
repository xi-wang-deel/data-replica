view: legalpad_product_user_events {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product_legalpad.legalpad_product_user_events
    -- if prod -- analytics.dbt_product_legalpad.legalpad_product_user_events
    ;;

  dimension_group: event {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."EVENT_DATE" ;;
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}."EVENT_NAME" ;;
  }

  dimension: ga_property {
    type: string
    sql: ${TABLE}."GA_PROPERTY" ;;
  }

  dimension: lp_product_event_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."LP_PRODUCT_EVENT_ID" ;;
  }

  dimension: lp_user_id {
    type: string
    sql: ${TABLE}."LP_USER_ID" ;;
  }

  dimension: num_events {
    type: number
    sql: ${TABLE}."NUM_EVENTS" ;;
  }

  dimension: page_path {
    type: string
    sql: ${TABLE}."PAGE_PATH" ;;
  }

  measure: count {
    type: count
    drill_fields: [event_name]
  }
}
