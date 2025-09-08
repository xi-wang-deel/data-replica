--stg_deel_peo__prism_resource_requests.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as prism_resource_request_id,
        public_id,
        external_entity_id,

        -- Strings
        description,
        status,
        resource,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_peo_stream', 'prism_resource_requests') }}
    where "_meta/op" != 'd'
)

select *
from final
