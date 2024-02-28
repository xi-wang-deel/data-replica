select
    fintech_invoice_payment_status,
    payin_id,
    invoice_id,
    reconciliation_id,
    fintech_revenue_reconciliation_usd,
    fintech_cost_reconciliation_usd,
    issued_at,
    reconciled_at

from analytics.dbt_finance.fintech__margin_payin
where
    is_paired_tms_transaction
    and (abs(fintech_revenue_reconciliation_usd) > 10000
         or abs(fintech_cost_reconciliation_usd) > 10000)
     and (reconciled_at::date = dateadd(day, -1, current_date()))

order by reconciled_at desc