-- stg_deel_public_stream__termination_impacts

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
        id as termination_impact_id,

        -- IDs
        public_id,
        organization_id,

        -- Strings
        status,
        title as termination_impact,
        description,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
        hiring_types,


        -- Other
        flow_published_at,
        created_at,
        updated_at

    from {{ source('deel_public_stream', 'termination_impacts_live') }}
    where meta_op != 'd'
)

select *
from final
