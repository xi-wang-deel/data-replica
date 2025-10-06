-- stg_deel_public_stream__equity_daily_mrr_metrics.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['hourly']
  )
}}
with final as (
    select
        --  IDs
        id as equity_daily_mrr_metrics_id,
        organization_id,

        -- Numbers
        total_amount as total_mrr_amount,
        active_profiles_count,

        -- Dates
        date as mrr_calculation_date,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        metadata

    from {{ source('deel_public_stream', 'equity_daily_mrr_metrics') }}
    where "_meta/op" != 'd'
)

select *
from final
