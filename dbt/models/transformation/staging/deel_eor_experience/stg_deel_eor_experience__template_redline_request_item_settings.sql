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
        created_at,
        updated_at

    from
        {{ source('deel_eor_experience', 'template_redline_request_item_settings') }}

    where
        _fivetran_deleted = false
)

select *
from final
