view: fact_invoices_payment_cycles {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_invoices.fact_invoices_payment_cycles
    -- if prod -- analytics.dbt_invoices.fact_invoices_payment_cycles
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
