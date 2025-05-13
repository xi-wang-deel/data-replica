-- stg_deel_public_stream__g2n_report_items

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as g2n_report_item_id,

        -- IDs
        organization_id,
        contract_id,
        g2n_report_id,

        -- Strings
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
        data,


        -- Other
        updated_at,
        deleted_at,
        flow_published_at,
        created_at

    from {{ source('deel_public_stream', 'g2n_report_items_live') }}
    where "_meta/op" != 'd'
)

select *
from final
