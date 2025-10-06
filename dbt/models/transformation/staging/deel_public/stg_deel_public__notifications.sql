-- stg_deel_public__notifications.sql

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
        id as notification_id,
        notification_type_id,
        profile_id,
        organization_id,
        hris_profile_id,
        public_id,

        -- Strings
        title,
        description,
        origin_code,
        action_text,
        icon,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        seen_at::timestamp_tz as seen_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        "_meta/op" = 'd' as _fivetran_deleted

    from
        {{ source('deel_public_stream', 'notifications') }}
    where
        "_meta/op" != 'd'
)

select *
from final
