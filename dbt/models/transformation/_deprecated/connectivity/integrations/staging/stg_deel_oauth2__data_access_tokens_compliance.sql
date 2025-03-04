-- stg_deel_oauth2__data_access_tokens_compliance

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
        id::string as access_token_id,
        organization_id::integer as organization_id,
        user_id::integer as user_id,
        profile_id::integer as profile_id,
        client_id::string as client_id,

        -- Strings
        status::string as status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp as created_at,
        updated_at::timestamp as updated_at,
        _fivetran_synced::timestamp as _fivetran_synced

        -- Semi-structured data
    from {{ source('oauth2_public', 'data_access_tokens_compliance') }}
    where
        true
        and _fivetran_deleted = false
        and try_to_number(organization_id) is not null
)

select *
from final
