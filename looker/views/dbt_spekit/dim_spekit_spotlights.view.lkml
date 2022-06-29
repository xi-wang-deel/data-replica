view: dim_spekit_spotlights {
  sql_table_name: "DBT_SPEKIT"."DIM_SPEKIT_SPOTLIGHTS"
    ;;


  dimension: spotlight_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."SPOTLIGHT_ID" ;;
  }

  dimension_group: spotlight_created {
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
    sql: ${TABLE}."SPOTLIGHT_CREATED_DATE" ;;
  }

  dimension: spotlight_name {
    type: string
    sql: ${TABLE}."SPOTLIGHT_NAME" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: teams_assigned_to_spot {
    type: string
    sql: ${TABLE}."TEAMS_ASSIGNED_TO_SPOT" ;;
  }
}
