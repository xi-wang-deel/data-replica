-- stg_deel_public__termination_impacts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        --IDs
        id as termination_impact_id,
        public_id,
        organization_id,

        -- Strings
        title as termination_impact,
        status,

        -- Numerics

        -- Booleans

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        hiring_types


    from {{ source('deel_public', 'termination_impacts') }}
    where _fivetran_deleted = false
)

select *
from final
