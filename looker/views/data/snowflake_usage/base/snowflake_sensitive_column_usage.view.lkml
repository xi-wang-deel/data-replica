view: snowflake_sensitive_column_usage {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.snowflake_sensitive_column_usage
   -- if prod -- analytics.data_internal.snowflake_sensitive_column_usage
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALAIN_ALAFRIZ' ;;
## Created date:06/24/24;;
## Updated date:06/24/24;;
## Description: 'Table containing Snowflake query history at granularity of column, table, user, and day. Only includes columns labeled sensitive at the Postgres layer.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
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

  dimension: column_name {
    type: string
    sql: ${TABLE}.column_name ;;
    description: "Name of the column queried"
  }

  dimension: is_looker_query {
    type: yesno
    sql: ${TABLE}.is_looker_query ;;
    description: "Boolean indiciating whether the query was run via Looker."
  }

  dimension: is_sensitive {
    type: yesno
    sql: ${TABLE}.is_sensitive ;;
    description: "Boolean indiciating whether a column holds sensitive information."
  }

  dimension: is_explicit_select {
    type: yesno
    sql: ${TABLE}.is_explicit_select ;;
    description: "Boolean indiciating whether the column was explicitly selected. If FALSE, column was selected as part of a 'select *' Note: May incorrectly appear as TRUE if a column of the same name from a different table was selected as part of the query."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
