-- stg_deel_eor_experience__template_redline_request_items.sql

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
        id as template_redline_request_item_id,
        template_redline_request_id,
        item_settings_id as template_redline_request_item_settings_id,

        -- Strings
        reason_to_change as redline_request_reason_type,
        custom_change as custom_redline_request_reason_type,
        status,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from
        {{ source('deel_eor_experience_stream', 'template_redline_request_items') }}

    where
        "_meta/op" != 'd'
)

select *
from final
