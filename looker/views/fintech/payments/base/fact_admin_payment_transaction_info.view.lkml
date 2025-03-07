view: fact_admin_payment_transaction_info {
  sql_table_name:
    -- if dev -- dev_analytics.payments.fact_admin_payment_transaction_info
    -- if prod -- analytics.payments.fact_admin_payment_transaction_info
    ;;

  dimension: payment_type {
    type: string
    sql: ${TABLE}."PAYMENT_TYPE" ;;
    description: "Payment transaction type currently manually defined by fintech: client_payment, returned_withdrawal, treasury_transaction, returned_eor, not_specified, or other"
  }

  dimension: payments_transaction_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."PAYMENTS_TRANSACTION_ID" ;;
  }

  dimension: review_status {
    type: string
    sql: ${TABLE}."REVIEW_STATUS" ;;
    description: "Review status: in_progress, skipped, pending, or completed"
  }

  dimension: allocation_status {
    type: string
    sql: ${TABLE}."ALLOCATION_STATUS" ;;
    description: "Explains for each payment_transaction_id if the payment allocation was: ALLOCATION_STATUS, FULLY_ALLOCATED, UNALLOCATED, or PARTIALLY_ALLOCATED"
  }

  dimension: withdrawal_id {
    type: number
    sql: ${TABLE}."WITHDRAWAL_ID" ;;
    description: "Linked withdrawal id (used for returned_withdrawal payment type)"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Organization id reference for the transaction"
  }

  dimension: org_id_source {
    type: string
    sql: ${TABLE}."ORG_ID_SOURCE" ;;
    description: "Indicates the source of the organization ID, AI or a Transactional source"
  }

  dimension: allocated_amount {
    type: number
    sql: ${TABLE}."ALLOCATED_AMOUNT" ;;
    description: "Represents the current allocated amount"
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
