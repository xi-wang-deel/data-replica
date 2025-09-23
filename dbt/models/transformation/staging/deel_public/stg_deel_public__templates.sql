-- stg_deel_public__templates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        --IDs
        id as template_id,
        teamid as team_id,
        profileid as profile_id,
        master_template_id,
        google_drive_id,
        organization_id,

        -- Strings
        title,
        country,
        type,
        editor_type,
        status,

        -- Numerics

        -- Booeleans
        --default as is_default,
        master as is_master,
        is_hidden,

        -- Dates

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at


    from {{ source('deel_public_stream', 'templates') }}
    where "_meta/op" != 'd'

)

select *
from final
