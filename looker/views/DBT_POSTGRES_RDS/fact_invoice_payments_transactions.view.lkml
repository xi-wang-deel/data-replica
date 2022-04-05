view: fact_invoice_payments_transactions {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_INVOICE_PAYMENTS_TRANSACTIONS"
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
