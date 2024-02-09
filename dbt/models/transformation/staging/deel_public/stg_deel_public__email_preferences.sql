-- stg_deel_public__email_preferences.sql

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
        id as email_preferences_id,
        profileid as profile_id,
        emailtemplategroupid as email_template_group_id,
        organization_id,

        -- Strings
        notification_format,

        -- Boolean
        optout as is_opt_out,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced,
        _fivetran_deleted

    from
        {{ source('deel_public', 'emailpreferences') }}
    where
        _fivetran_deleted = false
)

select *
from final
