# view: open_invoice_reconciliation {
#   sql_table_name:
#   -- if dev -- dev_analytics.accounting.reconciliation_open_invoices
#   -- if prod -- analytics.accounting.reconciliation_open_invoices
#   ;;

# ##################
# #---VIEW ADMIN---#
# ##################

# #{

# ## Owner:'ANTONIN_JANMOT' ;;
# ## Created date:02/01/25;;
# ## Updated date:02/01/25;;
# ## Description:'';;

# #}

# ##################
# #---DIMENSIONS---#
# ##################

# #{

#   dimension: platform_invoice_id {
#     type: string
#     sql: ${TABLE}.platform_invoice_id ;;
#     description: "Platform - Invoice id"
#   }

#   dimension: netsuite_invoice_id {
#     type: string
#     sql: ${TABLE}.netsuite_invoice_id ;;
#     description: "Netsuite - Invoice id"
#   }

#   dimension: platform_contract_id {
#     type: string
#     sql: ${TABLE}.platform_contract_id ;;
#     description: "Contract id"
#   }

#   dimension: platform_organization_id {
#     type: string
#     sql: ${TABLE}.platform_organization_id ;;
#     description: "Organization id"
#   }

#   dimension: platform_credit_note_invoice_id {
#     type: string
#     sql: ${TABLE}.platform_credit_note_invoice_id ;;
#     description: "Invoice id of credit note joined"
#   }

#   dimension: netsuite_transaction_line_id {
#     type: string
#     sql: ${TABLE}.netsuite_transaction_line_id ;;
#     description: "Only with source: netsuite_only. Transaction line id"
#   }

#   dimension: netsuite_journal_entry_id {
#     type: string
#     sql: ${TABLE}.netsuite_journal_entry_id ;;
#     description: "Only with source: netsuite_only. Journal entry id"
#   }

#   dimension: netsuite_external_id {
#     type: string
#     sql: ${TABLE}.netsuite_external_id ;;
#     description: "Only with source: netsuite_only. External id"
#   }

#   dimension: platform_refund_for {
#     type: string
#     sql: ${TABLE}.platform_refund_for ;;
#     description: "Id of invoice refunded"
#   }

#   dimension: platform_invoice_type {
#     type: string
#     sql: ${TABLE}.platform_invoice_type ;;
#     description: "Invoice type"
#   }

#   dimension: platform_payment_method {
#     type: string
#     sql: ${TABLE}.platform_payment_method ;;
#     description: "Payment method"
#   }

#   dimension: platform_invoice_status {
#     type: string
#     sql: ${TABLE}.platform_invoice_status ;;
#     description: "Invoice status"
#   }

#   dimension: platform_contract_type_main {
#     type: string
#     sql: ${TABLE}.platform_contract_type_main ;;
#     description: "Contract type main"
#   }

#   dimension: platform_currency {
#     type: string
#     sql: ${TABLE}.platform_currency ;;
#     description: "Invoice currency"
#   }

#   dimension: platform_parent_invoice_fintech_invoice_payment_status {
#     type: string
#     sql: ${TABLE}.platform_parent_invoice_fintech_invoice_payment_status ;;
#     description: "Fintech invoice payment status"
#   }

#   dimension: platform_parent_invoice_deel_organization_type {
#     type: string
#     sql: ${TABLE}.platform_parent_invoice_deel_organization_type ;;
#     description: "Deel organization type"
#   }

#   dimension: platform_parent_invoice_status {
#     type: string
#     sql: ${TABLE}.platform_parent_invoice_status ;;
#     description: "Parent invoice status"
#   }

#   dimension: netsuite_currency {
#     type: string
#     sql: ${TABLE}.netsuite_currency ;;
#     description: "Only with source: netsuite_only. Netsuite currency."
#   }

#   dimension: source {
#     type: string
#     sql: ${TABLE}.source ;;
#     description: "Source of the reconciliation, one of: platform_and_netsuite, platform_only, netsuite_only."
#   }

#   dimension: platform_amount {
#     type: number
#     value_format_name: decimal_2
#     sql: ${TABLE}.platform_amount ;;
#     description: "LC amount of the invoice"
#   }

#   dimension: platform_amount_usd {
#     type: number
#     value_format_name: usd_0
#     sql: ${TABLE}.platform_amount_usd ;;
#     description: "USD amount of the invoice"
#   }

#   dimension: netsuite_amount_usd {
#     type: number
#     value_format_name: usd_0
#     sql: ${TABLE}.netsuite_amount_usd ;;
#     description: "Netsuite USD amount of the invoice"
#   }

#   dimension: netsuite_amount {
#     type: number
#     value_format_name: decimal_2
#     sql: ${TABLE}.netsuite_amount ;;
#     description: "Netsuite LC amount of the invoice"
#   }

#   dimension: diff_platform_minus_netsuite_usd {
#     type: number
#     value_format_name: decimal_2
#     sql: ${TABLE}.diff_platform_minus_netsuite_usd ;;
#     description: "Difference between platorm and netsuite amount of the invoice in USD"
#   }

#   dimension: diff_platform_minus_netsuite {
#     type: number
#     value_format_name: usd_0
#     sql: ${TABLE}.diff_platform_minus_netsuite ;;
#     description: "Difference between platorm and netsuite amount of the invoice in LC"
#   }

#   dimension_group: platform_invoice_issued {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.platform_invoice_issued_at ;;
#     description: "Invoice issued date"
#   }

#   dimension_group: platform_invoice_paid {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.platform_invoice_paid_at ;;
#     description: "Invoice paid date"
#   }


#   dimension_group: platform_invoice_updated {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.platform_invoice_updated_at ;;
#     description: "Invoice updated date"
#   }

#   dimension_group: platform_credit_note_issued {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.platform_credit_note_issued_at ;;
#     description: "Credit note issued date"
#   }

#   dimension_group: platform_parent_invoice_paid {
#     type: time
#     timeframes: [
#       raw,
#       time,
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.platform_parent_invoice_paid_at ;;
#     description: "Parent invoice issued date"
#   }

#   dimension_group: netsuite_transaction {
#     type: time
#     timeframes: [
#       date,
#       week,
#       month,
#       quarter,
#       year
#     ]
#     sql: ${TABLE}.netsuite_transaction_date ;;
#     description: "Netsuite transaction date"
#   }

# #}

# }
