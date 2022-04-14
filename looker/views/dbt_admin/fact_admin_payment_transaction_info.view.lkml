view: fact_admin_payment_transaction_info {
  sql_table_name: "DBT_ADMIN"."FACT_ADMIN_PAYMENT_TRANSACTION_INFO"
    ;;

  dimension: payment_type {
    type: string
    sql: ${TABLE}."PAYMENT_TYPE" ;;
  }

  dimension: payments_transaction_id {
    type: number
    sql: ${TABLE}."PAYMENTS_TRANSACTION_ID" ;;
  }

  dimension: review_status {
    type: string
    sql: ${TABLE}."REVIEW_STATUS" ;;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      payments_transaction_id,
      payment_type,
      review_status
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }
}
