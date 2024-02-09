-- stg_deel_public__notification_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as notification_settings_id,
        profile_id,
        organization_id,

        -- Strings
        notification_format,

        -- Number
        daily_digest_hour,

        -- Timestamps
        _fivetran_synced,
        _fivetran_deleted

    from
        {{ source('deel_public', 'notification_settings') }}
    where
        _fivetran_deleted = false
)

select *
from final
