view: fact_admin_payment_transaction_info {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_admin.fact_admin_payment_transaction_info
    -- if prod -- analytics.dbt_admin.fact_admin_payment_transaction_info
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

  dimension: is_payment_notification_pending {
    type:  yesno
    sql: case
            when ${review_status} = 'pending'
              or (${payment_transactions.type} = 'INCOMING' AND ${admin_payments_transaction_info.review_status} is null)
              then true
            else false
         end ;;
    description: "Flag that tells us if for given peyment there is payment notification pending."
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
