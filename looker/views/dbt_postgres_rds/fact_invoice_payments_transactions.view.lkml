view: fact_invoice_payments_transactions {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_invoices.fact_invoice_payments_transactions
    -- if prod -- analytics.dbt_invoices.fact_invoice_payments_transactions
    ;;

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: payments_transaction_id {
    type: number
    sql: ${TABLE}."PAYMENTS_TRANSACTION_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
