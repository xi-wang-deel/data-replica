view: salesforce_activities {
  sql_table_name: "DBT_SALES"."SALESFORCE_ACTIVITIES"
    ;;

  dimension: primary_key {
    primary_key: yes
    hidden:  yes
    sql: ${TABLE}."UNIQUE_ACTIVITY_KEY" ;;
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension_group: created_date {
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
    sql: ${TABLE}."CREATED_DATE" ;;
  }

  dimension_group: end_date_time {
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
    sql: ${TABLE}."END_DATE_TIME" ;;
  }

  dimension_group: last_modified_date {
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
    sql: ${TABLE}."LAST_MODIFIED_DATE" ;;
  }

  dimension: owner_id {
    type: string
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: inbound_product_interest {
    type: string
    sql: ${TABLE}."INBOUND_PRODUCT_INTEREST" ;;
  }

  dimension: response_status_cp {
    type: string
    sql: ${TABLE}."RESPONSE_STATUS_CP" ;;
  }

  dimension: event_took_place {
    type: string
    sql: CASE WHEN ${end_date_time_time} <= current_timestamp() then 'Took place' else 'Has not taken place' end;;
  }

  dimension: activity_category {
    type: string
    sql: ${TABLE}."ACTIVITY_CATEGORY" ;;
  }

  dimension: activity_subtype {
    type: string
    sql: ${TABLE}."ACTIVITY_SUBTYPE" ;;
  }

  dimension: activity_type {
    type: string
    sql: ${TABLE}."ACTIVITY_TYPE" ;;
  }

  dimension: gap_in_minutes_between_activities {
    type: number
    sql: ${TABLE}."GAP_IN_MINUTES_BETWEEN_ACTIVITIES" ;;
  }

  measure: sum_gap_in_minutes_between_activities {
    type: sum
    sql: ${gap_in_minutes_between_activities} ;;
    drill_fields: [drill_details*]
  }

  measure: avg_gap_in_minutes_between_activities {
    type: average
    precision: 2
    sql: ${gap_in_minutes_between_activities} ;;
    drill_fields: [drill_details*]
  }

  measure: count {
    type: count
    drill_fields: [drill_details*]
  }

  measure: count_unique_activity_types {
    type: count_distinct
    sql: ${activity_type} ;;
    drill_fields: [drill_details*]
  }

  set: drill_details {
    fields: [account_id, owner_id, activity_category, activity_type, sum_gap_in_minutes_between_activities]
  }

}
