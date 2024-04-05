view: fact_bts_payment_requests {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_payments.fact_bts_payment_requests
        -- if prod -- analytics.dbt_payments.fact_bts_payment_requests
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."BTS_AMOUNT" ;;
  }

  dimension: bts_request_id {
    type: number
    sql: ${TABLE}."BTS_REQUEST_ID" ;;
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
    sql: ${TABLE}."BTS_REQUEST_CREATED_AT";;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."BTS_CURRENCY" ;;
  }

  dimension: purpose {
    type: string
    sql: ${TABLE}."BTS_PURPOSE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."BTS_STATUS" ;;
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
    sql: ${TABLE}."BTS_REQUEST_UPDATED_AT" ;;
  }

  dimension: uuid {
    type: string
    sql: ${TABLE}."UUID" ;;
  }

  measure: count_distinct_id {
    type: count_distinct
    sql: ${bts_request_id} ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
