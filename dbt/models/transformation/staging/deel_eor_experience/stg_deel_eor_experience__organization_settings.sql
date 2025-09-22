-- stg_deel_eor_experience__organization_settings.sql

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
        id as eor_organization_setting_id,
        organization_id,

        -- Booleans
        null::boolean as is_eor_ea_library_enabled,
        amendment_approval_invitation_enabled as is_eor_amendment_approval_invitation_enabled,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from
        {{ source('deel_eor_experience_stream', 'organization_settings') }}
    where "_meta/op" != 'd'

)

select *
from final
