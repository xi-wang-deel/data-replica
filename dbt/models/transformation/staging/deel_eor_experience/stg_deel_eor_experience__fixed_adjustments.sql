-- stg_deel_eor_experience__fixed_adjustments

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as fixed_adjustment_id,
        adjuster_profile_id,
        eor_sow_id,
        parent_fixed_adjustment_id,

        -- Strings
        status,
        value,
        description,

        -- Numerics
        -- Booleans
        is_recurring,
        is_amended,
        -- Dates
        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_eor_experience_stream', 'fixed_adjustments') }}
    where
        "_meta/op" != 'd'
)

select *
from final
