-- stg_deel_wiki__users.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'user_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as user_id,
        providerid as provider_id,
        providerkey as provider_key,
        -- Strings
        name as user_name,
        email as user_email,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        createdat::timestamp_tz as user_created_at,
        updatedat::timestamp_tz as user_updated_at,
        lastloginat::timestamp_tz as user_last_login_at,
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at


        -- Semi-structured data

    from {{ source('wikijs_public_stream', 'users') }}
    where "_meta/op" != 'd'
)

select *
from final
