-- stg_deel_public_stream__hris_profile_labels_live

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
        id as hris_profile_label_id,

        -- IDs
        hris_profile_id,
        hris_label_id,

        -- Strings
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        created_at,
        updated_at,
        flow_published_at

    from {{ source('deel_public_stream', 'hris_profile_labels_live') }}
    where "_meta/op" != 'd'
)

select *
from final
