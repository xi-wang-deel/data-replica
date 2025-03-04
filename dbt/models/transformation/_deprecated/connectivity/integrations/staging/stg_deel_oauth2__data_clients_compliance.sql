-- stg_deel_oauth2__data_clients_compliance

{{
  config(
    materialized = 'view',
    schema = 'deel_oauth2',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id::string as client_id,
        organization_id::integer as organization_id,
        consumer_id::string as consumer_id,

        -- Strings
        name::string as name,
        pub_status_id::string as status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp as created_at,
        updated_at::timestamp as updated_at,
        _fivetran_synced::timestamp as _fivetran_synced

        -- Semi-structured data
    from {{ source('oauth2_public', 'data_clients_compliance') }}
    where
        true
        and _fivetran_deleted = false
)

select *
from final
