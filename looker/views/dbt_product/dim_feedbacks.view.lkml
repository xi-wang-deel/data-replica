view: dim_feedbacks {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_feedbacks
    -- if prod -- analytics.dbt_product.dim_feedbacks
    ;;

  ##################
#---VIEW ADMIN---#
##################

## Owner: Guillermo Garcia
## Created date: 2024-01-30
## Updated date: 2024-01-30
## Description: Visualize product feeedback on Looker.


##################
#---DIMENSIONS---#
##################


  dimension: category_type {
    type: string
    label: "Feedback category (product)"
    group_label: "Feedback dimensions"
    sql: ${TABLE}."CATEGORY_TYPE" ;;
    description: "This field defines towards which product feedback was given"
  }

  dimension: contract_id {
    type: number
    label: "Contract ID"
    group_label: "Feedback dimensions"
    sql: ${TABLE}."CONTRACT_ID" ;;
    description: "Contract ID that provided the feedback (if any)"
  }

  dimension: country {
    type: string
    label: "Country"
    group_label: "Feedback dimensions"
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
    description: "Country from which the feedback was provided"
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT";;
  }

  dimension_group: deleted {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."DELETED_AT";;
  }

  dimension: feedback_id {
    type: number
    label: "Feedback ID"
    group_label: "Feedback dimensions"
    primary_key: yes
    sql: ${TABLE}."FEEDBACK_ID" ;;
    description: "Primary key (ID) of the feedback"
  }

  dimension: profile_id {
    type: number
    label: "Profile ID"
    group_label: "Feedback dimensions"
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: text {
    type: string
    label: "Feedback text"
    group_label: "Feedback dimensions"
    sql: ${TABLE}."TEXT" ;;
  }

  dimension: topic {
    type: string
    label: "Feedback topic"
    group_label: "Feedback dimensions"
    sql: ${TABLE}."TOPIC" ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT";;
  }

  dimension: user_type {
    type: string
    label: "User type"
    group_label: "Feedback dimensions"
    sql: ${TABLE}."USER_TYPE" ;;
    description: "Type of user who gave the feedback"
  }

#################
#--- MEASURES ---#
#################


  measure: count {
    type: count
  }
}
