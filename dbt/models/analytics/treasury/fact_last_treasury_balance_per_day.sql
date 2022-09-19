{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with last_balance_per_day_per_account as (
    select
        tb.financial_account_key,
        tb.financial_account_id,
        date_trunc('day', tb.created_at) as created_at,
        max(tb.balance_id) as last_balance_id
    from
        {{ active_snapshot('treasury_balances_snapshot') }} as tb
    group by 1,2,3
),

last_balance_available_per_calendar_day as (
    select
        d.date,
        tb.financial_account_id,
        tb.financial_account_key,
        max(tb.created_at) as created_at        --get most recent available balance per day per account so we use created_at
    from
        {{ ref('dim_date') }} as d
    left join last_balance_per_day_per_account as tb
        on tb.created_at <= d.date
    where d.date between '2020-11-12' and current_date()
    group by 1,2,3
),

conversion as (
    select
        fxt.conversion_date::date as created_at_fx,
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as conv_rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
),

base as (
    select
        lba.date,
        lba.created_at,
        lbpd.last_balance_id as balance_id,
        tu.email as creator_email,
        tb.creator_type,
        tb.financial_account_key,
        tb.financial_account_id,
        tb.balance,
        tb.provider,
        tb.name,
        tb.currency,
        coalesce(tb.usd_balance, round(tb.balance / c.conv_rate, 2)) as balance_usd,
        case
            when tb.currency = 'USD' then 1
            when nullif(tb.balance, 0) is null or nullif(tb.usd_balance, 0) is null then round(c.conv_rate, 2)
            else round(tb.balance / tb.usd_balance, 2)
        end as fx_rate
    from
        last_balance_available_per_calendar_day as lba
    left join
        last_balance_per_day_per_account as lbpd
        on lbpd.created_at = lba.created_at
        and lbpd.financial_account_key = lba.financial_account_key
    left join
        {{ active_snapshot('treasury_balances_snapshot') }} as tb
        on lbpd.last_balance_id = tb.balance_id
    left join
        {{ active_snapshot('treasury_users_snapshot') }} as tu
        on tu.user_id = tb.creator_user_id
    left join conversion as c
        on tb.currency = c.to_currency
        and lba.date::date = c.created_at_fx
    order by lba.date desc
),

min_balance_x_month as (
    select
        b.financial_account_key,
        b.date,
        b.balance_id
    from
    base as b
    qualify row_number() over(partition by b.financial_account_key, date_trunc('month', b.date) order by b.created_at desc) = 1
),

max_balance_x_month as (
    select
        b.financial_account_key,
        b.date,
        b.balance_id
    from
    base as b
    qualify row_number() over(partition by b.financial_account_key, date_trunc('month', b.date) order by b.created_at asc) = 1
)

select
    b.date,
    b.created_at,
    b.balance_id,
    b.creator_email,
    b.creator_type,
    b.financial_account_key,
    b.financial_account_id,
    b.balance,
    b.provider,
    b.name,
    b.currency,
    b.balance_usd,
    b.fx_rate,
    case
        when mb.balance_id is not null
        then true
    end as min_month_balance,
    case
        when mxb.balance_id is not null
        then true
    end as max_month_balance,
    case
        when min_month_balance = true then 'First'
        when max_month_balance = true then 'Last'
    end as balance_monthly_phase

from
    base as b
left join min_balance_x_month as mb
    on mb.balance_id = b.balance_id
    and mb.date = b.date
left join max_balance_x_month as mxb
    on mxb.balance_id = b.balance_id
    and mxb.date = b.date
