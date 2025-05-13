-- stg_deel_public_stream__custom_termination_reasons_live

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
        id as custom_termination_reason_id,

        -- IDs
        organization_id,
        public_id,
        suggested_termination_reason_id,

        -- Strings
        "_meta/op" as meta_op,
        description,
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
        hiring_types,

        -- Other
        flow_published_at,
        created_at,
        cancelled_at,
        updated_at

    from {{ source('deel_public_stream', 'custom_termination_reasons_live') }}
    where "_meta/op" != 'd'
)

select *
from final
