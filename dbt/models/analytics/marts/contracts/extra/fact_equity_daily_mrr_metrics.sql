-- fact_equity_daily_mrr_metrics.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        equity_daily_mrr_metrics_id,
        organization_id,

        -- Numbers
        total_mrr_amount,
        active_profiles_count,

        -- Dates
        mrr_calculation_date,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        metadata

    from {{ ref('stg_deel_public_stream__equity_daily_mrr_metrics') }}
    where organization_id not in ('34305', '169771')
)

select *
from final
