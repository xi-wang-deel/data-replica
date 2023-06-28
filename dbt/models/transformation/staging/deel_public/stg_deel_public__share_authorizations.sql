-- stg_deel_public__share_authorizations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::int as share_authorization_id,
        resource_id::int as resource_id,
        created_by_profile_id::int as created_by_profile_id,

        -- Strings
        oid::varchar(255) as oid,
        resource_type::varchar(255) as resource_type,

        -- Numerics

        -- Booleans
        is_revoked::boolean as is_revoked,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        expired_at::timestamp_tz as expired_at,
        revoked_at::timestamp_tz as revoked_at

        -- Semi-structured data

    from {{ source('deel_public', 'share_authorizations') }}
)

select *
from final
