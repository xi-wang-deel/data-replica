view: fact_spekit_product_views {
  sql_table_name: "DBT_SPEKIT"."FACT_SPEKIT_PRODUCT_VIEWS"
    ;;

  dimension: view_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."VIEW_ID" ;;
  }

  dimension: spek_id {
    type: string
    hidden: yes
    sql: ${TABLE}."SPEK_ID" ;;
  }

  dimension: user_id {
    type: string
    hidden: yes
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension_group: view {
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
    sql: ${TABLE}."VIEW_DATE" ;;
  }

  measure: views_count {
    type: count
    drill_fields: []
  }
}
