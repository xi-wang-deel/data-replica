-- stg_deel_adjustments__reviews

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as review_id,
        adjustment_id,
        reviewer_profile_id,
        -- Strings
        status,
        reason,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at
    -- Semi-structured data
    from
        {{ source('deel_adjustments_stream', 'adjustment_reviews') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
