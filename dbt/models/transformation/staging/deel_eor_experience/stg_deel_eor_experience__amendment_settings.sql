-- stg_deel_eor_experience__amendment_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
  )
}}

with final as (
    select

        --primary key
        id as amendment_settings_id,

        --strings
        country,

        --booleans
        countersign_enabled,
        probation_removal_allowed,
        backdating_allowed,

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_eor_experience_stream', 'amendment_settings') }}
    where "_meta/op" != 'd'
)

select *
from final
