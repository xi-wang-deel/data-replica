view: fact_invoices_payment_cycles {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_INVOICES_PAYMENT_CYCLES"
    ;;

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: payment_cycle_id {
    type: number
    sql: ${TABLE}."PAYMENT_CYCLE_ID" ;;
  }
}
