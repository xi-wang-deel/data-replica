{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "transform"]
) }}

with main_data as (
    select
        d.date,
        tb.financial_account_id,
        tb.name,
        tb.provider,
        max(tb.balance_id) as last_balance_id
    from
        {{ ref('dim_date') }} as d
    left join
        {{ active_snapshot('treasury_balances_snapshot') }} as tb
        on d.date >= date_trunc('day', tb.created_at)
    where tb.dbt_valid_to is null
        and d.date between '2020-11-12' and current_date()
    group by 1,2,3,4
)

select
    md.date,
    tb.balance_id,
    tb.created_at,
    tu.email as creator_email,
    tb.creator_type,
    tb.financial_account_id,
    tb.balance,
    tb.provider,
    tb.name,
    tb.currency,
    tb.usd_balance,
    case
        when tb.balance = 0 then null
        else nullif((tb.usd_balance / tb.balance),0)
    end as fx_rate

from
    main_data as md
    left join
        {{ active_snapshot('treasury_balances_snapshot') }} as tb
        on md.last_balance_id = tb.balance_id
    left join
        {{ active_snapshot('treasury_users_snapshot') }} as tu
        on tu.user_id = tb.creator_user_id