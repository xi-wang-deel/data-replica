-- stg_deel_eor_experience__template_redline_request_item_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as template_redline_request_item_settings_id,

        -- Strings
        requested_change,
        code as redline_request_type,

        -- Booleans
        is_advanced,
        enabled as is_enabled,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from
        {{ source('deel_eor_experience_stream', 'template_redline_request_item_settings') }}

    where
        "_meta/op" != 'd'
)

select *
from final
