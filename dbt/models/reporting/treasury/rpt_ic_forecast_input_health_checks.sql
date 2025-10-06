-- rpt_ic_forecast_input_health_checks.sql

{{
  config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    transient = false,
    incremental_strategy = 'append',
    schema = 'treasury',
    tags = ['daily'],
    full_refresh = false
  )
}}

with payment_cycle as (
    select
        current_date()::date as date,
        count(*) as count_future_records_pc
    from {{ ref('ic_forecast_model_input_payment_cycle_enriched') }}
    where due_at > current_date()
),

payin_enriched as (
    select
        current_date()::date as date,
        count(distinct previous_payout_financial_account_id) as unique_financial_accounts
    from {{ ref('ic_forecast_model_input_payin_enriched') }}

),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['pc.date']) }} as unique_key,
        -- Strings
        -- Numerics
        pc.count_future_records_pc,
        pe.unique_financial_accounts,
        -- Booleans
        -- Dates
        pc.date as snapshot_date
        -- Timestamps
        -- Semi-structured data
    from payment_cycle as pc
        left join payin_enriched as pe
            on pc.date = pe.date
)

select *
from final

{% if is_incremental() %}
    where snapshot_date > (select max(snapshot_date) from {{ this }})
{% endif %}
