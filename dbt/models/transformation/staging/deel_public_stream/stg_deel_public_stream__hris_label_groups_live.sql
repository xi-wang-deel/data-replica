-- stg_deel_public_stream__hris_label_groups_live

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
        id as hris_label_group_id,

        -- IDs
        organization_id,

        -- Strings
        name,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        created_at,
        flow_published_at

    from {{ source('deel_public_stream', 'hris_label_groups_live') }}
    where "_meta/op" != 'd'
)

select *
from final
