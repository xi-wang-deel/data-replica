-- stg_roots_engage__app_connection.sql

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
        uuid as app_connection_id,
        company_id,
        app_credentials_id,


        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        last_sync_started as last_sync_started_at,
        last_sync_finished as last_sync_finished_at,
        trial_ends_at

        -- Semi-structured data

    from {{ source('engage_engage', 'roots_appconnection') }}
    where _fivetran_deleted = false
)

select *
from final
