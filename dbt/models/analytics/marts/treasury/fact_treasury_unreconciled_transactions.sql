-- fact_treasury_unreconciled_transactions.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["hourly"]
) }}

with final as (
    select
        reconciliation_id,
        external_financial_account_id,
        is_reconciled,
        deel_platform_type,
        deel_platform_id,
        date_trunc('day', dbt_updated_at) as updated_date,
        date_trunc('day', created_at) as created_date,
        dateadd(day, -7, created_at) as delayed_date
    from
    {{ active_snapshot('treasury_reconciliations_snapshot') }}
)

select *
from final
