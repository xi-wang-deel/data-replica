-- contractor_balances_daily

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        contractor_balances_daily_id,

        -- Strings
        profile_id,
        admin_link_to_profile,
        count_balance_days_type,
        currency,
        contract_contractor_type,

        -- Numerics
        balance_eod_usd,
        balance_eod_lc,
        deel_balance_eod_usd,
        deel_balance_eod_lc,
        count_positives_balance_days,
        count_negative_balance_days,

        -- Booleans
        is_last_day_month,
        is_deel_internal,
        has_currently_active_contract,

        -- Dates
        balance_date,

        -- Timestamps
        last_synced as _fivetran_synced

    from {{ ref('int_contractor_balances_daily') }}
)

select * from final
