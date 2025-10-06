-- stg_deel_public__notification_types.sql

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
        id as notification_type_id,

        -- Strings
        code,
        deel_team,
        description_template,
        title_template,

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        "_meta/op" = 'd' as _fivetran_deleted

    from
        {{ source('deel_public_stream', 'notification_types') }}
    where
        "_meta/op" != 'd'
)

select *
from final
