select
    fintech_invoice_payment_status,
    payin_id,
    invoice_id,
    reconciliation_id,
    client_payment_invoice_type,

    fintech_revenue_reconciliation_usd,
    payment_amount,
    amount,
    deel_fee,
    fintech_revenue,

    fintech_cost_reconciliation_usd,
    total_cashin_usd,
    total_fees_usd,

    is_paired_tms_transaction

from analytics.dbt_finance.fintech__margin_payin
where
    is_paired_tms_transaction
    and (abs(fintech_revenue_reconciliation_usd) > 10000
         or abs(fintech_cost_reconciliation_usd) > 10000)

order by issued_at desc