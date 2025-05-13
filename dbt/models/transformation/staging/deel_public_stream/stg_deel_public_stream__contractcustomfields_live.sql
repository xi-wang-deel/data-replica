-- stg_deel_public_stream__contractcustomfields_live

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
        id as contract_custom_field_id,

        -- IDs
        contractid,
        hris_custom_field_value_id,
        oldcustomfieldid,
        public_id,
        customfieldid,

        -- Strings
        raw_value,
        value,
        "_meta/op" as meta_op,

        -- Numerics
        numeric_value,

        -- Booleans

        -- Dates
        value_date,

        -- Timestamps

        -- Semi-structured data

        -- Other
        updatedat,
        createdat,
        flow_published_at,
        deletedat

    from {{ source('deel_public_stream', 'contractcustomfields_live') }}
    where "_meta/op" != 'd'
)

select *
from final
