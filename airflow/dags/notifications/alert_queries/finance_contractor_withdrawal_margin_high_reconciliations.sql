select
    withdrawal_id,
    tms_financial_transaction_id,
    final_cash_gap_reconciliation_usd,
    initial_withdrawal_amount_usd,
    total_cashout_usd,
    fintech_margin_usd,
    tms_transaction_date,
    reconciled_at

from analytics.dbt_finance.contractor_withdrawals_fintech_margin
where
    tms_is_reconciled
    and abs(final_cash_gap_reconciliation_usd) > 10000
    and (reconciled_at::date = dateadd(day, -1, current_date()))
order by reconciled_at desc