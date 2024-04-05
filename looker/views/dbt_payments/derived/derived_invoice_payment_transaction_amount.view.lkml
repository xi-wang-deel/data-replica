
view: derived_invoice_payment_transaction_amount {
  derived_table: {
    sql: SELECT
          parent_invoices."INVOICE_ID"  AS "parent_invoices.invoice_id",
          ABS(COALESCE(CAST( ( SUM(DISTINCT (CAST(FLOOR(COALESCE( ( payment_transactions."AMOUNT" ) ,0)*(100*1.0)) AS DECIMAL(38,0))) + (TO_NUMBER(MD5( payment_transactions."PAYMENT_TRANSACTION_ID"  ), 'XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX') % 1.0e27)::NUMERIC(38, 0) ) - SUM(DISTINCT (TO_NUMBER(MD5( payment_transactions."PAYMENT_TRANSACTION_ID"  ), 'XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX') % 1.0e27)::NUMERIC(38, 0)) )  AS DOUBLE PRECISION) / CAST((100*1.0) AS DOUBLE PRECISION), 0)) AS "payment_transactions.sum_transactions_amount"
      FROM  dev_analytics.dbt_postgres_rds.fact_invoices
          -- if prod -- analytics.dbt_postgres_rds.fact_invoices
           AS parent_invoices
      LEFT JOIN  dev_analytics.dbt_invoices.fact_invoice_payments_transactions
          -- if prod -- analytics.dbt_invoices.fact_invoice_payments_transactions
           AS invoice_payments_transactions ON (parent_invoices."INVOICE_ID") = (invoice_payments_transactions."INVOICE_ID")
      LEFT JOIN  dev_analytics.dbt_payments.fact_payment_transactions
              -- if prod -- analytics.dbt_payments.fact_payment_transactions
           AS payment_transactions ON (invoice_payments_transactions."PAYMENTS_TRANSACTION_ID") = (payment_transactions."PAYMENT_TRANSACTION_ID")
      WHERE (payment_transactions."TYPE" ) = 'INCOMING' AND ((parent_invoices."IS_PARENT_INVOICE") = true )
      GROUP BY
          1
      ORDER BY
          2 DESC ;;
  }

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

  dimension: parent_invoice_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."parent_invoices.invoice_id" ;;
    description: "Parent invoice id"
  }

  dimension: total_transactions_amount {
    type: number
    sql: ${TABLE}."payment_transactions.sum_transactions_amount" ;;
    description: "Sum of payment transactions"
  }

  set: detail {
    fields: [
        parent_invoice_id,
        total_transactions_amount
    ]
  }
}
