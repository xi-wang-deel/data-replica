view: treasury_vendor_payments {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.treasury_vendor_payments
   -- if prod -- analytics.treasury.treasury_vendor_payments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:08/27/24;;
## Updated date:08/27/24;;
## Description:'pulling together a central table for vendor payments and link to vendor bills or vendor credits';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.unique_key ;;
    description: "surrogate key for vendor_payment_id , bill_id and credit_id"
  }

  dimension: vendor_payment_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.vendor_payment_id ;;
    description: "Reference to Vendor Payment"
  }

  dimension: vendor_bill_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.vendor_bill_id ;;
    description: "Unique identifier for the Vendor Bill"
  }

  dimension: vendor_credit_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.vendor_credit_id ;;
    description: "Unique identifier for the Vendor Credit"
  }

  dimension: netsuite_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.netsuite_id ;;
    description: "ID of entity on NetSuite"
  }

  dimension: vendor_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.vendor_id ;;
    description: "Reference to Vendor"
  }

  dimension: creator_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.creator_id ;;
    description: "Added by"
  }

  dimension: authorizer_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.authorizer_id ;;
    description: "Authorised by"
  }

  dimension: financial_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_transaction_id ;;
    description: "Id of the outgoing financial transaction"
  }

  dimension: debtor_financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.debtor_financial_account_id ;;
    description: "Reference to the debtor - Deel Financial Account"
  }

  dimension: beneficiary_vendor_bank_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.beneficiary_vendor_bank_account_id ;;
    description: "Reference to the beneficiary - Vendor Bank Account"
  }

  dimension: ap_mapping_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.ap_mapping_id ;;
    description: "Reference to AP Mapping"
  }

  dimension: deel_legal_entity_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.deel_legal_entity_id ;;
    description: "Reference to Deel Legal Entity linked to Vendor Credit"
  }

  dimension: memo {
    type: string
    sql: ${TABLE}.memo ;;
    description: "Memo of the Vendor Credit"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of the Vendor Credit"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the Vendor"
  }

  dimension: payment_type {
    type: string
    sql: ${TABLE}.payment_type ;;
    description: "payment_type"
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}.creator_type ;;
    description: "Added by type"
  }

  dimension: result {
    type: string
    sql: ${TABLE}.result ;;
    description: "Transfer operation result as returned by Payments service"
  }

  dimension: operation_result {
    type: string
    sql: ${TABLE}.operation_result ;;
    description: "Transfer operation result as returned by Payments service"
  }

  dimension: deny_reason {
    type: string
    sql: ${TABLE}.deny_reason ;;
    description: "The reason for denying the payment if it has been denied"
  }

  dimension: client_ref {
    type: string
    sql: ${TABLE}.client_ref ;;
    description: "Unique, client reference of the payment, sent to payment provider and stored in payments.Payment.clientRef"
  }

  dimension: exchange_rate {
    type: number
    group_label: " FX"
    sql: ${TABLE}.exchange_rate ;;
    description: "Total exchange rate for Vendor Credit."
  }

  dimension: bill_amount_total_lc {
    type: number
    group_label: " LC"
    sql: ${TABLE}.bill_amount_total_lc ;;
    description: "amount total of bill, in local currency"
  }

  dimension: bill_amount_total_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.bill_amount_total_usd ;;
    description: "amount total of bill, in USD"
  }

  dimension: credit_amount_total_lc {
    type: number
    group_label: " LC"
    sql: ${TABLE}.credit_amount_total_lc ;;
    description: "amount total of credit, in local currency"
  }

  dimension: credit_amount_total_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.credit_amount_total_usd ;;
    description: "amount total of credit, in USD"
  }

  dimension: credit_amount_unapplied_total_lc {
    type: number
    group_label: " LC"
    sql: ${TABLE}.credit_amount_unapplied_total_lc ;;
    description: "unapplied amount total of credit, in local currency"
  }

  dimension: credit_amount_unapplied_total_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.credit_amount_unapplied_total_usd ;;
    description: "unapplied amount total of credit, in USD"
  }

  dimension: amount_total_from_bills_lc {
    type: number
    group_label: " LC"
    sql: ${TABLE}.amount_total_from_bills_lc ;;
    description: "Total amount of the Vendor Bills, in local currency"
  }

  dimension: amount_total_from_bills_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.amount_total_from_bills_usd ;;
    description: "Total amount of the Vendor Bills, in USD"
  }

  dimension: amount_total_from_credits_lc {
    type: number
    group_label: " LC"
    sql: ${TABLE}.amount_total_from_credits_lc ;;
    description: "Total amount of the Vendor Credits, in local currency"
  }

  dimension: amount_total_from_credits_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}.amount_total_from_credits_usd ;;
    description: "Total amount of the Vendor Credits, in USD"
  }

  dimension_group: authorized_at {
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
    sql: ${TABLE}.authorized_at ;;
    description: "When the payment was authorised"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "The timestamp when the row was created"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "The timestamp when the row was updated"
  }

  dimension_group: first_failed_at {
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
    sql: ${TABLE}.first_failed_at ;;
    description: "The timestamp when the payment failed for the first time"
  }

  dimension_group: _fivetran_synced {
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
    sql: ${TABLE}._fivetran_synced ;;
    hidden: yes
    description: "The UTC timestamp when Fivetran last successfully synced the row."
  }

#}

}
