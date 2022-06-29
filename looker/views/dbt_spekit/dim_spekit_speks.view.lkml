view: dim_spekit_speks {
  sql_table_name: "DBT_SPEKIT"."DIM_SPEKIT_SPEKS"
    ;;


  dimension: spek_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."SPEK_ID" ;;
  }

  dimension_group: spek_created {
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
    sql: ${TABLE}."SPEK_CREATED_DATE" ;;
  }

  dimension_group: spek_last_edited {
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
    sql: ${TABLE}."SPEK_LAST_EDITED_DATE" ;;
  }

  dimension: spek_name {
    type: string
    sql: ${TABLE}."SPEK_NAME" ;;
  }

  dimension: spek_topics {
    type: string
    sql: ${TABLE}."SPEK_TOPICS" ;;
  }

  dimension: spek_type {
    type: string
    sql: ${TABLE}."SPEK_TYPE" ;;
  }
}
