-- stg_deel_credit_control__credit_control_tags

{{
  config(
    materialized = 'view',
    schema = 'deel_credit_control',
    tags = ['quicksync']
  )
}}

with final as (
    select
        -- IDs
        id as tag_id,
        -- Strings
        key as tag_key,
        label as tag_label,
        -- Numerics
        screening_cadence_in_hours,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data
    from
        {{ source('deel_credit_control_stream', 'credit_control_tags') }}
    where
        true
        and "_meta/op" != 'd'
)

select *
from final
