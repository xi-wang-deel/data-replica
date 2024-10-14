view: fact_mobility_wait_list_subscriptions {
  sql_table_name:
    -- if dev -- dev_analytics.mobility.fact_mobility_wait_list_subscriptions
    -- if prod -- analytics.mobility.fact_mobility_wait_list_subscriptions
    ;;

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: feature {
    type: string
    sql: ${TABLE}."FEATURE" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: question_1_visa_needed_country {
    type: string
    sql: ${TABLE}."QUESTION_1_VISA_NEEDED_COUNTRY" ;;
  }

  dimension: question_2_has_entity_in_country {
    type: string
    sql: ${TABLE}."QUESTION_2_HAS_ENTITY_IN_COUNTRY" ;;
  }

  dimension: question_3_number_of_people_for_visas {
    type: number
    sql: ${TABLE}."QUESTION_3_NUMBER_OF_PEOPLE_FOR_VISAS" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: wait_list_event_id {
    type: number
    sql: ${TABLE}."WAIT_LIST_EVENT_ID" ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: []
  }


}
