view: fact_payment_requests {
  sql_table_name: "DBT_PAYMENTS"."FACT_PAYMENT_REQUESTS"
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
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
    sql: ${TABLE}."REQUEST_CREATED_AT";;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: external_id {
    type: string
    sql: ${TABLE}."EXTERNAL_ID" ;;
  }

  dimension: product {
    type: string
    sql: ${TABLE}."PRODUCT" ;;
  }

  dimension: request_id {
    type: number
    sql: ${TABLE}."REQUEST_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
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
    sql: ${TABLE}."REQUEST_UPDATED_AT" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_distinct_country {
    type: count_distinct
    sql: ${employment_country}  ;;
  }
}
