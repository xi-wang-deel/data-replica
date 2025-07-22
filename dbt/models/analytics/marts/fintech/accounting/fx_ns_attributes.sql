-- fx_ns_attributes

{{
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'accounting',
        tags = ['hourly']
    )
}}

with final as (
    select
        unique_key,

        -- Strings
        base_currency,
        source_currency,
        period,
        granularity,
        type,

        -- Numerics
        avg_exchange_rate

    from {{ ref('int_fx_ns_attributes') }}
)

select *
from final
