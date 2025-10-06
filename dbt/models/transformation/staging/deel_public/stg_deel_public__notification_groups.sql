-- stg_deel_public__notification_groups.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id as notification_group_id,

        -- Strings
        title as notification_group_title,
        nullif(description, '') as notification_group_description,
        lower(default_notification_format) as default_notification_format,
        permission,

        -- Booleans
        coalesce(hidden, false) as is_hidden,
        is_daily_digest_disabled,
        lower(default_notification_format) = 'consolidated' as is_in_daily_digest,

        -- Timestamps
        createdat::timestamp_tz as notification_group_created_at,
        updatedat::timestamp_tz as notification_group_updated_at,
        _record_merged_at::timestamp_tz as fivetran_synced_at

    from {{ source('deel_public_stream', 'notification_groups') }}
    where
        "_meta/op" != 'd'
        and deletedat is null

)

select *
from final
