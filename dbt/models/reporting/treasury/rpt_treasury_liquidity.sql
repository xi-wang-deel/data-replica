-- rpt_treasury_liquidity

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}


with unioned as (
     {{ dbt_utils.union_relations([ref('rpt_treasury_liquidity_daily_unpivot'), ref('rpt_treasury_liquidity_daily_history')]) }} --noqa
),

expected_payout_correction as (
    select
        b.unique_key,
        b.entity_name,
        coalesce(j.amount_usd, b.amount_usd) as amount_usd,
        coalesce(j.amount_with_sign_usd, b.amount_with_sign_usd) as amount_with_sign_usd,
        coalesce(j.amount_eod_fx_usd, b.amount_eod_fx_usd) as amount_eod_fx_usd,
        coalesce(j.amount_eod_fx_with_sign_usd, b.amount_eod_fx_with_sign_usd) as amount_eod_fx_with_sign_usd,
        b.is_month_last_day_or_now,
        b.is_assets,
        b.is_liabilities,
        b.is_liquidity_equation,
        b.date,
        b.saved_at

    from unioned as b
    left join unioned as j
        on  b.saved_at is not null
        and b.entity_name in ('GP_MONTHLY_EXPECTED_PAYOUTS_USD', 'EOR_MONTHLY_EXPECTED_PAYOUTS_USD', 'LIABILITIES_MONTHLY_EXPECTED_PAYOUTS_USD')
        and j.saved_at is not null
        and j.date=b.date
        and j.entity_name=b.entity_name
        and j.saved_at::date = b.date
),

final as (
    select
    {{ dbt_utils.generate_surrogate_key(['unique_key', 'saved_at']) }} as surrogate_key,
    iff(saved_at is not null, 'snapshot', 'live') as report_type,
    *

    from expected_payout_correction
)

select * from final