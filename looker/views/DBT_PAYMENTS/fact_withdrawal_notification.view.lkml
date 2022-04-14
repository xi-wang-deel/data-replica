view: fact_withdrawal_notification {
  sql_table_name: "DBT_PAYMENTS"."FACT_WITHDRAWAL_NOTIFICATION"
    ;;

  dimension_group: completed {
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
    sql: CAST(${TABLE}."COMPLETED_AT" AS TIMESTAMP_NTZ) ;;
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

  dimension: data {
    type: string
    sql: ${TABLE}."DATA" ;;
  }

  dimension: external_ref {
    type: string
    sql: ${TABLE}."EXTERNAL_REF" ;;
  }

  dimension: notes {
    type: string
    sql: ${TABLE}."NOTES" ;;
  }

  dimension: notification_type {
    type: string
    sql: ${TABLE}."NOTIFICATION_TYPE" ;;
  }

  dimension: ops_review_status {
    type: string
    sql: ${TABLE}."OPS_REVIEW_STATUS" ;;
  }

  dimension: payment_id {
    type: number
    sql: ${TABLE}."PAYMENT_ID" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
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

  dimension: withdrawal_notification_id {
    type: number
    sql: ${TABLE}."WITHDRAWAL_NOTIFICATION_ID" ;;
    primary_key: yes
  }

  #######################
  # MEASURES
  #######################

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_rfis {
    type: sum
    sql:  case when ${notification_type} = 'RFI' then 1 else 0 end ;;
    drill_fields: []
  }
}
