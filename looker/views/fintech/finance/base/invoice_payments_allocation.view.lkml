view: invoice_payments_allocation {
  sql_table_name:
   -- if dev -- dev_analytics.finance.invoice_payments_allocation
   -- if prod -- analytics.finance.invoice_payments_allocation
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:02/11/25;;
## Updated date:02/11/25;;
## Description:'';;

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
    description: "Surrogate key generated using invoice_payments_transaction_id and financial_transaction_id"
  }

  dimension: payments_transaction_allocations_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.payments_transaction_allocations_id ;;
    description: "Unique id for payments_transaction_allocations_id"
  }

  dimension: payments_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.payments_transaction_id ;;
    description: "Foreign key. References public.transaction.id"
  }

  dimension: invoice_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.invoice_id ;;
    description: "Foreign key. References public.invoice.id"
  }

  dimension: organization_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Unique identifier of each organization"
  }

  dimension: financial_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_transaction_id ;;
    description: "Unique identifier of each TMS financial transaction"
  }

  dimension: reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id ;;
    description: "Unique identifier of each TMS Reconciliation"
  }

  dimension: deel_platform_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.deel_platform_id ;;
    description: "Unique identifier to link to an admin event"
  }

  dimension: financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_account_id ;;
    description: "Unique identifier of each TMS financial account"
  }

  dimension: netsuite_journal_entry_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.netsuite_journal_entry_id ;;
    description: "Unique identifier to link to an Netsuite Migration ID"
  }

  dimension: ipt_join_type {
    type: string
    sql: ${TABLE}.ipt_join_type ;;
    description: "Identify how the IPT is joined with tms:
- Using deel_platform_type = 'InvoicePaymentTransaction', will use IPT
- Using deel_platform_type = 'Invoice', it can use invoice_id or IPT"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "missing_treasury_amount: wasn't able to join with the treasury transaction
no_issues_allocation_amount: no issues, amount to be allocated is positive
issues_with_allocation_amount: issues, amount to be allocated is negative (it's allocated in the platform more than there is in TMS)"
  }

  dimension: payment_transaction_type {
    type: string
    sql: ${TABLE}.payment_transaction_type ;;
    description: "If payment transaction is different from the invoice relationship:
- many-to-many or many-to-one: InvoicePaymentTransaction
- one-to-one: Invoice"
  }

  dimension: deel_platform_type {
    type: string
    sql: ${TABLE}.deel_platform_type ;;
    description: "Describes the treasury transaction admin event type"
  }

  dimension: tms_provider {
    type: string
    sql: ${TABLE}.tms_provider ;;
    description: "Financial Transaction payment provider"
  }

  dimension: financial_account_name {
    type: string
    sql: ${TABLE}.financial_account_name ;;
    description: "TMS financial account name"
  }

  dimension: financial_account_currency {
    type: string
    sql: ${TABLE}.financial_account_currency ;;
    description: "TMS financial account currency"
  }

  dimension: direction {
    type: string
    sql: ${TABLE}.direction ;;
    description: "Financial transaction direction (INCOMING or OUTGOING)          "
  }

  dimension: allocation_status {
    type: string
    sql: ${TABLE}.allocation_status ;;
    description: "Explains for each payment_transaction_id if the payment allocation was:
ALLOCATION_STATUS, FULLY_ALLOCATED, UNALLOCATED, or PARTIALLY_ALLOCATED          "
  }

  dimension: resource_type {
    type: string
    sql: ${TABLE}.resource_type ;;
    description: "from payments_transaction_allocations, describes the source: MANUAL_REFUND, CLIENT_BALANCE,PAYMENT_STATEMENT"
  }

  dimension: allocated_to_balance {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.allocated_to_balance ;;
    description: "Amount in local currency allocated to the client balance
Uses the client_balance_transactions to capture the amount"
  }

  dimension: refunded_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.refunded_amount ;;
    description: "refunded amount amount, when resource_type = 'MANUAL_REFUND'"
  }

  dimension: allocated_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.allocated_amount ;;
    description: "Amount in LC that the payments_transaction_id paid for each invoice_id
    One payment_transaction_id can pay a percentage or the full invoice amount
    One invoice can be paid by many payment_transaction_id"
  }

  dimension: allocated_amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.allocated_amount_usd ;;
    description: "Amount in USD that the payments_transaction_id paid for each invoice_id
    One payment_transaction_id can pay a percentage or the full invoice amount
    One invoice can be paid by many payment_transaction_id          "
  }

  dimension: total_allocated_to_invoices_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.total_allocated_to_invoices_amount ;;
    description: "Sum of the allocated amount per payments_transaction_id          "
  }

  dimension: tms_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.tms_amount ;;
    description: "Financial Transaction amount in LC"
  }

  dimension: tms_fee {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.tms_fee ;;
    description: "Financial Transaction fee in LC"
  }

  dimension: tms_usd_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.tms_usd_amount ;;
    description: "Financial Transaction amount in USD"
  }

  dimension: tms_usd_fee {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.tms_usd_fee ;;
    description: "Financial Transaction fee in USD"
  }

  dimension: total_allocated_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.total_allocated_amount ;;
    description: "Sum of total_allocated_to_invoices_amount + allocated_to_balance"
  }

  dimension: to_be_allocated_amount {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.to_be_allocated_amount ;;
    description: "Difference between (TMS Amount + TMS fee) - total_allocated_amount"
  }

  dimension: is_duplicated_ipt {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_duplicated_ipt ;;
    description: "Boolean, true if count of invoice_payments_transaction_id > 1"
  }

  dimension: is_financial_transaction_duplicated {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_financial_transaction_duplicated ;;
    description: "Boolean, true if the count of financial_transaction_id > 1
    If true, this typically indicates an error in the TMS reconciliation process          "
  }

  dimension: is_automatically_reconciled {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_automatically_reconciled ;;
    description: "Boolean, true if the payment transaction for that invoice was automatically reconciled (not manually by payment ops)"
  }

  dimension: reserved_funds_for_invoice {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.reserved_funds_for_invoice ;;
    description: "Amount from allocation tool when resource_type = 'RESERVED_FUNDS'"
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
    sql: ${TABLE}.created_at ;;
    description: "Payment transactions created at          "
  }

  dimension_group: tms_created {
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
    sql: ${TABLE}.tms_created_at ;;
    description: "Financial transaction created at"
  }

  dimension_group: tms_reconciled {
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
    sql: ${TABLE}.tms_reconciled_at ;;
    description: "Financial reconcilation created at"
  }

#}

}
