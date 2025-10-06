merge into
    analytics.rpt_treasury.rpt_treasury_liquidity_daily_history as target_table
using (
    select
        unique_key,
        entity_name,
        date,
        amount_usd,
        amount_with_sign_usd,
        amount_eod_fx_usd,
        amount_eod_fx_with_sign_usd

    from
        analytics.rpt_treasury.rpt_treasury_liquidity_daily_history
    where
        date = '2025-05-31'
        and saved_at = '2025-06-12'
        and entity_name in ('IC_BALANCE_USD')

) as source_table
    on
        target_table.entity_name = source_table.entity_name
        and target_table.date = source_table.date
when matched
and target_table.date = '2025-05-31'
and to_date(target_table.saved_at) in (
    '2025-06-07', '2025-06-08', '2025-06-09', '2025-06-10', '2025-06-11'
)
then update set
    target_table.amount_usd = source_table.amount_usd,
    target_table.amount_with_sign_usd = source_table.amount_with_sign_usd,
    target_table.amount_eod_fx_usd = source_table.amount_eod_fx_usd,
    target_table.amount_eod_fx_with_sign_usd = source_table.amount_eod_fx_with_sign_usd;
