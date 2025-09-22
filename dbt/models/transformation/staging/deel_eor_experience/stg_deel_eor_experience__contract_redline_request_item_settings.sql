-- stg_deel_eor_experience__contract_redline_request_item_settings.sql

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
        id as redline_request_item_settings_id,

        -- Strings
        code as redline_request_type,

        -- Numerics
        -- Booleans
        is_advanced,
        enabled as is_enabled,
        -- Dates
        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at
    -- Semi-structured data

    from {{ source('deel_eor_experience_stream', 'contract_redline_request_item_settings') }}
    where "_meta/op" != 'd'

)

select *
from final
