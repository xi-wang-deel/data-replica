view: fact_csat_ratings {
  sql_table_name:
    -- if dev -- dev_analytics.core.fact_csat_ratings
    -- if prod -- analytics.core.fact_csat_ratings
    ;;

  dimension: action {
    type: string
    sql: ${TABLE}."ACTION" ;;
  }

  dimension: category {
    type: string
    sql: ${TABLE}."CATEGORY" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: open_replay_session_id {
    type: string
    sql: ${TABLE}."OPEN_REPLAY_SESSION_ID" ;;
  }

  dimension: client_id {
    type: string
    sql:  ${TABLE}."CLIENT_ID";;
  }

  dimension: platform {
    type: string
    sql:  ${TABLE}."PLATFORM";;
    description: "what type of platform was the user making the review from, web, ios, android"
  }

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

  dimension: message {
    type: string
    sql: ${TABLE}."MESSAGE" ;;
  }

  dimension: product {
    type: string
    sql: ${TABLE}."PRODUCT" ;;
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}."TEAM_NAME" ;;
  }

  dimension: product_vertical {
    type: string
    sql: ${TABLE}."PRODUCT_VERTICAL" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: rating {
    type: string
    sql: ${TABLE}."RATING" ;;
  }

  dimension: review_id {
    type: number
    sql: ${TABLE}."REVIEW_ID" ;;
  }

  dimension: message_category {
    type: string
    sql: ${TABLE}."MESSAGE_CATEGORY" ;;
  }


#/* --------------------------------------------------------------------- */
#/*                                                                       */
#/*                                MEASURES                               */
#/*                                                                       */
#/* --------------------------------------------------------------------- */

  measure: total_number_reviews {
    type: count_distinct
    sql: ${review_id};;
    drill_fields: [rating_details*]
  }

  measure: number_of_good_reviews {
    type: count_distinct
    sql:
      case
        when ${rating} = 'good'
          then ${review_id}
      end;;
    drill_fields: [rating_details*]
  }

  measure: number_of_neutral_reviews {
    type: count_distinct
    sql:
      case
        when ${rating} = 'neutral'
          then ${review_id}
      end;;
    drill_fields: [rating_details*]
  }

  measure: number_of_bad_reviews {
    type: count_distinct
    sql:
      case
        when ${rating} = 'bad'
          then ${review_id}
      end;;
    drill_fields: [rating_details*]
  }

  measure: CSAT_score {
    type: number
    value_format_name: percent_0
    sql: ${number_of_good_reviews} / nullif(${total_number_reviews},0);;
  }

  set: rating_details {
    fields: [review_id, product, contract_oid, client_id, team_name, profile_id, rating, action, category, message, created_date]
  }
}
