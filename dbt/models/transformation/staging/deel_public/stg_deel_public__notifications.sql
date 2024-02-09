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
        created_at,
        updated_at,
        seen_at,
        _fivetran_synced,
        _fivetran_deleted

    from
        {{ source('deel_public', 'notifications') }}
    where
        _fivetran_deleted = false
)

select *
from final
