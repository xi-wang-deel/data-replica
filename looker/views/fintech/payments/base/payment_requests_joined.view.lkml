view: payment_requests_joined {
    sql_table_name:
        -- if dev -- dev_analytics.payments.payment_requests_joined
        -- if prod -- analytics.payments.payment_requests_joined
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: bts_amount {
    type: number
    sql: ${TABLE}."BTS_AMOUNT" ;;
  }

  dimension: bts_currency {
    type: string
    sql: ${TABLE}."BTS_CURRENCY" ;;
  }

  dimension: bts_purpose {
    type: string
    sql: ${TABLE}."BTS_PURPOSE" ;;
  }

  dimension: payout_type {
    type: string
    description: "specifies either payout type is net salary or off-cycle or liabilities"
    sql: ${TABLE}."PAYOUT_TYPE" ;;
  }

  dimension: payer {
    type: string
    description: "source of debtor details"
    sql: ${TABLE}."PAYER" ;;
  }

  dimension_group: bts_request_created {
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
    sql: ${TABLE}."BTS_REQUEST_CREATED_AT" ;;
  }

  dimension: bts_request_id {
    type: number
    sql: ${TABLE}."BTS_REQUEST_ID" ;;
  }

  dimension_group: bts_request_updated {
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

  dimension: bts_status {
    type: string
    sql: ${TABLE}."BTS_STATUS" ;;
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

  dimension_group: request_created_at {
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

  dimension: request_id {
    type: number
    sql: ${TABLE}."REQUEST_ID" ;;
  }

  dimension_group: request_updated_at {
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
    sql: ${TABLE}."REQUEST_UPDATED_AT";;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: uuid {
    type: string
    sql: ${TABLE}."UUID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_distinct_countries {
    type: count_distinct
    sql: ${employment_country}  ;;
  }

  measure: count_distinct_automated_countries {
    type: count_distinct
    sql: case
          when ${bts_status} = 'SUCCESS' then ${employment_country}
        end  ;;
  }
}
