select
    withdrawal_id,
    tms_financial_transaction_id,
    final_cash_gap_reconciliation_usd,
    initial_withdrawal_amount_usd,
    total_cashout_usd,
    fintech_margin_usd,
    tms_transaction_date

from analytics.dbt_finance.contractor_withdrawals_fintech_margin
where
    tms_is_reconciled
    and abs(final_cash_gap_reconciliation_usd) > 10000
order by tms_transaction_date desc