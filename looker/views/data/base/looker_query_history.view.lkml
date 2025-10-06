view: looker_query_history {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.looker_query_history
   -- if prod -- analytics.data_internal.looker_query_history
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALAIN_ALAFRIZ' ;;
## Created date:06/25/24;;
## Updated date:06/25/24;;
## Description: 'Looker query history including Snowflake query ID's and query text. Data retrieved from System Activity.' ;;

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

  dimension: looker_history_id {
    type: number
    sql: ${TABLE}.looker_history_id ;;
    description: "Unique ID of Looker History"
  }

  dimension: snowflake_query_id {
    type: string
    sql: ${TABLE}.snowflake_query_id ;;
    description: "Unique Snowflake Query ID. Can be joined to Snowflake Query History and Snowflake Column/Table Usage"
  }

  dimension: looker_history_slug {
    type: string
    sql: ${TABLE}.looker_history_slug ;;
    description: "Unique Slug included in Snowflake query text"
  }

  dimension: looker_query_id {
    type: number
    sql: ${TABLE}.looker_query_id ;;
    description: "ID of Looker query. Corresponds to each saved Looker query, not each query run."
  }

  dimension: looker_user_id {
    type: number
    sql: ${TABLE}.looker_user_id ;;
    description: "Looker User ID"
  }

  dimension: looker_dashboard_id {
    type: number
    sql: ${TABLE}.looker_dashboard_id ;;
    description: "ID of Looker Dashboard through which the query was run"
  }

  dimension: looker_history_status {
    type: string
    sql: ${TABLE}.looker_history_status ;;
    description: "Query status"
  }

  dimension: looker_history_result_source {
    type: string
    sql: ${TABLE}.looker_history_result_source ;;
    description: "Indicates whether query results were obtained via a Snowflake query or the Looker cache"
  }

  dimension: looker_explore {
    type: string
    sql: ${TABLE}.looker_explore ;;
    description: "Name of Looker Explore through which the query was run"
  }

  dimension: looker_user_name {
    type: string
    sql: ${TABLE}.looker_user_name ;;
    description: "Looker User Name"
  }

  dimension: snowflake_user_name {
    type: string
    sql: ${TABLE}.snowflake_user_name ;;
    description: "Snowflake User Name (if available) of user who ran the query via Looker"
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}.user_email ;;
    description: "Looker User Email"
  }

  dimension: looker_dashboard_title {
    type: string
    sql: ${TABLE}.looker_dashboard_title ;;
    description: "Title of Looker Dashboard through which the query was run"
    link: {
      url: "[looker_query_history.looker_dashboard_url]"
    }
  }

  dimension: query_text {
    type: string
    sql: ${TABLE}.query_text ;;
    description: "Raw SQL text of query"
  }

  dimension: looker_history_created_date {
    type: date
    sql: ${TABLE}.looker_history_created_date ;;
    description: "Date when query was run on Looker"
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
    description: "Start time of Snowflake query"
  }

  dimension_group: extracted_from_looker_at {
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
    sql: ${TABLE}.extracted_from_looker_at ;;
    description: "Time when history data was extracted via the Looker API"
  }

  dimension: looker_query_fields {
    type: string
    sql: ${TABLE}.looker_query_fields ;;
    description: "List of Looker fields included in the query"
  }

  dimension: looker_dashboard_url {
    type: string
    sql: ${TABLE}.looker_dashboard_url ;;
    description: "URL of Looker Dashboard through which the query was run"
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
