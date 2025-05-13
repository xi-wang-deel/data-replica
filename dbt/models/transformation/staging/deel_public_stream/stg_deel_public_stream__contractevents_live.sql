-- stg_deel_public_stream__contractevents_live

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
        id as contract_events_id,

        -- IDs
        adminuserid,
        contractid,
        profileid,
        public_id,

        -- Strings
        "_meta/op" as meta_op,
        type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
        payload,

        -- Other
        createdat,
        flow_published_at,
        updatedat

    from {{ source('deel_public_stream', 'contractevents_live') }}
    where "_meta/op" != 'd'
)

select *
from final
