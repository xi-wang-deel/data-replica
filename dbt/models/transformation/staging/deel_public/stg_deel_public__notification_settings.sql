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
        null::varchar as notification_format,

        -- Number
        daily_digest_hour,

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        "_meta/op" = 'd' as _fivetran_deleted

    from
        {{ source('deel_public_stream', 'notification_settings') }}
    where
        "_meta/op" != 'd'
)

select *
from final
