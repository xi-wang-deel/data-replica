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
        _fivetran_synced


        -- Semi-structured data

    from {{ source('wiki_public', 'users') }}
    where _fivetran_deleted = false
)

select *
from final
