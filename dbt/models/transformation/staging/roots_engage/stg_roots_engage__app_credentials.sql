-- stg_roots_engage__app_credentials.sql

{{
  config(
    materialized = 'view',
    schema = 'roots_engage',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        uuid as app_credential_id,
        app_id,


        -- Strings
        bot_name,
        app_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at

        -- Semi-structured data

    from {{ source('engage_engage', 'roots_appcredentials') }}
    where _fivetran_deleted = false
)

select *
from final

