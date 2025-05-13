-- stg_deel_public_stream__equity_types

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
        id as equity_type_id,

        -- IDs
        organization_id,
        public_id,

        -- Strings
        name,
        "_meta/op" as meta_op,

        -- Numerics
        "order" as equity_type_order,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data


        -- Other
        flow_published_at,
        created_at,
        updated_at

    from {{ source('deel_public_stream', 'equity_types') }}
    where "_meta/op" != 'd'
)

select *
from final
