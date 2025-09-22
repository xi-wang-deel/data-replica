-- stg_deel_eor_experience__amendment_settings_items.sql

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
        id as amendment_settings_item_id,

        --ids
        amendment_settings_id,

        --strings
        item,
        setting_type,

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_eor_experience_stream', 'amendment_settings_items') }}
    where "_meta/op" != 'd'
)

select *
from final
