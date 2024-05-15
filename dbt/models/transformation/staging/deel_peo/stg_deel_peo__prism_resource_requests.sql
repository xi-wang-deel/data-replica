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
        created_at,
        updated_at

    from {{ source('deel_peo', 'prism_resource_requests') }}
    where _fivetran_deleted = false
)

select *
from final
