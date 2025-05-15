-- stg_deel_public_stream__termination_reasons_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as termination_reason_id,

        -- IDs

        -- Strings
        frequency,
        "_meta/op" as meta_op,
        name as termination_reason,
        type as termination_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        flow_published_at

    from {{ source('deel_public_stream', 'termination_reasons_live') }}
    where "_meta/op" != 'd'
)

select *
from final
