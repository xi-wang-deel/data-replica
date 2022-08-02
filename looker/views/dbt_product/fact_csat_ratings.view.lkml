view: fact_csat_ratings {
  sql_table_name: "DBT_PRODUCT"."FACT_CSAT_RATINGS"
    ;;

  dimension: action {
    type: string
    sql: ${TABLE}."ACTION" ;;
  }

  dimension: category {
    type: string
    sql: ${TABLE}."CATEGORY" ;;
  }

  dimension: contract_iod {
    type: string
    sql: ${TABLE}."CONTRACT_IOD" ;;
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

#/* --------------------------------------------------------------------- */
#/*                                                                       */
#/*                                MEASURES                               */
#/*                                                                       */
#/* --------------------------------------------------------------------- */

  measure: total_number_reviews {
    type: count_distinct
    sql: ${review_id};;
  }

  measure: number_of_good_reviews {
    type: count_distinct
    sql:
      case
        when ${rating} = 'good'
          then ${review_id}
      end;;
  }

  measure: number_of_neutral_reviews {
    type: count_distinct
    sql:
      case
        when ${rating} = 'neutral'
          then ${review_id}
      end;;
  }

  measure: number_of_bad_reviews {
    type: count_distinct
    sql:
      case
        when ${rating} = 'bad'
          then ${review_id}
      end;;
  }

  measure: CSAT_score {
    type: number
    value_format_name: percent_0
    sql: ${number_of_good_reviews} / ${total_number_reviews};;
  }
}
