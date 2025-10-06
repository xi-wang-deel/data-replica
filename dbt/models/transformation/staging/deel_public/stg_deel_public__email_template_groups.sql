-- stg_deel_public__email_template_groups.sql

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
        id as email_template_group_id,

        -- Strings
        description,
        permission,
        title,

        -- Booleans
        hidden as is_hidden,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced,
        _fivetran_deleted

    from
        {{ source('deel_public', 'emailtemplategroups') }}
    where
        _fivetran_deleted = false
)

select *
from final
