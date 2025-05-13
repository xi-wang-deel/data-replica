-- stg_deel_public_stream__hris_termination_severance_requests_live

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
        id as hris_termination_severance_requests_id,

        -- IDs
        termination_details_id,

        -- Strings
        type,
        time_unit,
        "_meta/op" as meta_op,
        currency,
        state,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        flow_published_at,
        created_at

    from {{ source('deel_public_stream', 'hris_termination_severance_requests_live') }}
    where "_meta/op" != 'd'
)

select *
from final
