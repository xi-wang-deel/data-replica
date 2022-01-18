{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

with main_data as (
    select
        tb.financial_account_id,
        to_char(tb.created_at, 'YYYY-MM-DD') as created_day,
        max(tb.balance_id) as last_balance_id
    from {{ active_snapshot('treasury_balances_snapshot') }} tb
    group by 1,2
)

select
    tb.balance_id,
    tb.created_at,
    tu.email as creator_email,
    tb.creator_type,
    tb.financial_account_id,
    tb.balance,
    tb.provider,
    tb.name,
    tb.currency,
    tb.usd_balance
from {{ active_snapshot('treasury_balances_snapshot') }} tb
    left join {{ active_snapshot('treasury_users_snapshot') }} tu
        on tu.user_id = tb.creator_user_id
    join main_data md
        on md.last_balance_id = tb.balance_id