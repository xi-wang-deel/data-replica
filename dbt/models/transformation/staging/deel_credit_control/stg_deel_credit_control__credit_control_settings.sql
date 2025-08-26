-- stg_deel_credit_control__credit_control_settings

{{
  config(
    materialized = 'view',
    schema = 'deel_credit_control',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as settings_id,
        legal_entity_id,
        -- Strings
        -- Numerics
        -- Booleans
        gp_early_payouts_allowed as has_gp_early_payouts_allowed,
        gp_notifications_enabled as has_gp_notifications_enabled,
        eor_early_payouts_allowed as has_eor_early_payouts_allowed,
        eor_notifications_enabled as has_eor_notifications_enabled,
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data
    from
        {{ source('deel_credit_control_stream', 'credit_control_settings') }}
    where
        "_meta/op" != 'd'
)

select *
from final
