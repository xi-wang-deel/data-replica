view: fact_spekit_product_searches {
  sql_table_name: "DBT_SPEKIT"."FACT_SPEKIT_PRODUCT_SEARCHES"
    ;;

  dimension: search_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."SEARCH_ID" ;;
  }

  dimension: keywords {
    type: string
    sql: ${TABLE}."KEYWORDS" ;;
  }

  dimension_group: search {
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
    sql: ${TABLE}."SEARCH_DATE" ;;
  }

  dimension: user_id {
    type: string
    hidden: yes
    sql: ${TABLE}."USER_ID" ;;
  }

  measure: searches_count {
    type: count
    drill_fields: []
  }
}
