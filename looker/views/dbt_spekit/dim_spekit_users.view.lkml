view: dim_spekit_users {
  sql_table_name: "DBT_SPEKIT"."DIM_SPEKIT_USERS"
    ;;


  dimension: user_id {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}."USER_EMAIL" ;;
  }

  dimension: user_teams {
    type: string
    sql: ${TABLE}."USER_TEAMS" ;;
  }
}
