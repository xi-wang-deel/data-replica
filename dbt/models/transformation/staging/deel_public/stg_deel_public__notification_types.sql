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
        _fivetran_synced,
        _fivetran_deleted

    from
        {{ source('deel_public', 'notification_types') }}
    where
        _fivetran_deleted = false
)

select *
from final
