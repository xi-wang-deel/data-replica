view: snowflake_table_usage {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.snowflake_table_usage
   -- if prod -- analytics.data_internal.snowflake_table_usage
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JUAN_DOMINGOS' ;;
## Created date:11/28/24;;
## Updated date:11/28/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      user_name,
      user_email,
      query_start_time_date,
      reference,
      is_looker_query,
      is_human_user,
      is_sensitive,
      query_count_distinct
    ]
  }

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique Key"
  }

  dimension: query_id {
    type: string
    sql: ${TABLE}.query_id ;;
    description: "Unique ID of the query"
  }

  dimension: user_name {
    type: string
    sql: ${TABLE}.user_name ;;
    description: "Snowflake user who accessed the table/column. If the query is a Looker query, shows the Snowflake user name of the Looker
    user who ran the query."
  }

  dimension: user_name_raw {
    type: string
    sql: ${TABLE}.user_name_raw ;;
    description: "Actual Snowflake user who accessed the table/column. For Looker queries, user_name_raw = 'LOOKER_USER'."
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}.user_email ;;
    description: "Email of the user who accessed the table/column. If the query is a Looker query, shows the email of the Looker
    user who ran the query."
  }

  dimension_group: query_start_time {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.query_start_time ;;
    description: "Query Start Time"
  }

  dimension: reference {
    type: string
    sql: ${TABLE}.reference ;;
    description: "Full name of the table including database, schema, and table name proper."
  }

  dimension: db {
    type: string
    sql: ${TABLE}.db ;;
    description: "Database of the table queried"
  }

  dimension: table_schema {
    type: string
    sql: ${TABLE}.table_schema ;;
    description: "Schema of the table queried"
  }

  dimension: table_name {
    type: string
    sql: ${TABLE}.table_name ;;
    description: "Name of the table queried"
  }

  dimension: is_looker_query {
    type: yesno
    sql: ${TABLE}.is_looker_query ;;
    description: "Boolean indiciating whether the query was run via Looker."
  }

  dimension: is_human_user {
    type: yesno
    sql: ${TABLE}.is_human_user ;;
    description: "Column indicating if query was performed by an actual human user, and not one of Deel's automated mechanisms (e.g. DBT, Airflow)"
  }

  dimension: is_sensitive {
    type: yesno
    sql: ${TABLE}.is_sensitive ;;
    description: "Boolean indiciating whether a table holds sensitive information. Returns true if at least one column in the table is sensitive."
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: query_count_distinct {
    group_label: "Snowflake queries count"
    hidden: no
    type: count_distinct
    sql: ${TABLE}.query_id ;;
    drill_fields: [detail*]
  }

#}

}
