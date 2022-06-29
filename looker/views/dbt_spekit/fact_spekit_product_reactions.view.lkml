view: fact_spekit_product_reactions {
  sql_table_name: "DBT_SPEKIT"."FACT_SPEKIT_PRODUCT_REACTIONS"
    ;;


  dimension: reaction_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}."REACTION_ID" ;;
  }

  dimension: reaction {
    type: string
    sql: ${TABLE}."REACTION" ;;
  }

  dimension_group: reaction {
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
    sql: ${TABLE}."REACTION_DATE" ;;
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

  measure: reactions_count {
    type: count
    drill_fields: []
  }
}
