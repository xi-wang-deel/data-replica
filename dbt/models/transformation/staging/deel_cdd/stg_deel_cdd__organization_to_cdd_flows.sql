-- stg_deel_cdd__organization_to_cdd_flows

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as cdd_organization_flow_id,

        -- IDs
        organization_id,

        -- Strings
        flow,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd_stream', 'organization_to_cdd_flows') }}
    where "_meta/op" != 'd'
)

select *
from final
