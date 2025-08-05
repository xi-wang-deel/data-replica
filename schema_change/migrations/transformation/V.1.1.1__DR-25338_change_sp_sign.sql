merge into
    transformation.fintech.reconciliation_account_receivable_snapshot as target_table
using (
    select
        dbt_scd_id,
        platform_amount_usd * -1 as platform_amount_usd,
        platform_amount_lc * -1 as platform_amount_lc
    from
        transformation.fintech.reconciliation_account_receivable_snapshot
)
    as source_table
    on
        target_table.dbt_scd_id = source_table.dbt_scd_id
when matched
and target_table.date = '2025-07-25'
then update set
    target_table.platform_amount_usd = source_table.platform_amount_usd,
    target_table.platform_amount_lc = source_table.platform_amount_lc;
