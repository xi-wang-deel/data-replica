view: fact_spekit_product_spotlights {
  sql_table_name: "DBT_SPEKIT"."FACT_SPEKIT_PRODUCT_SPOTLIGHTS"
    ;;

  dimension: unique_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."UNIQUE_ID" ;;
  }

  dimension: user_id {
    type: string
    hidden: yes
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: spotlight_id {
    type: string
    hidden: yes
    sql: ${TABLE}."SPOTLIGHT_ID" ;;
  }

  dimension_group: last_engaged {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LAST_ENGAGED_DATE" ;;
  }

  dimension_group: last_snoozed {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LAST_SNOOZED_DATE" ;;
  }

  dimension_group: last_viewed {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."LAST_VIEWED_DATE" ;;
  }

  measure: total_engagements {
    type: sum
    sql: ${TABLE}."TOTAL_ENGAGEMENTS" ;;
  }

  measure: total_snoozes {
    type: sum
    sql: ${TABLE}."TOTAL_SNOOZES" ;;
  }

  measure: total_views {
    type: sum
    sql: ${TABLE}."TOTAL_VIEWS" ;;
  }
}
