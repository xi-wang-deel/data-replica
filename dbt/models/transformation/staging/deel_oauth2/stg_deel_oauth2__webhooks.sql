-- stg_deel_oauth2__webhooks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_oauth2',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::string as webhook_id,
        organization_id::integer as organization_id,
        signing_key::string as signing_key,

        -- Strings
        description::string as description,
        api_version::string as api_version,
        url::string as url,
        name::string as name,
        events::string as events,
        status::string as status,

        -- Numerics

        -- Booleans
        internal::boolean as is_internal,
        hidden::boolean as is_hidden,

        -- Dates

        -- Timestamps
        created_at::timestamp as created_at,
        updated_at::timestamp as updated_at,
        deleted_at::timestamp as deleted_at,
         _fivetran_synced::timestamp as _fivetran_synced

        -- Semi-structured data
    from {{ source('oauth2_webhooks', 'webhooks') }}
    where
        true
        and _fivetran_deleted = false
        and deleted_at is null
)

select *
from final



