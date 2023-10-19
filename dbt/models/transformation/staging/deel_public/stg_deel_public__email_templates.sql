-- stg_deel_public__email_templates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        --IDs
        id as email_template_id,
        emailtemplategroupid as email_template_group_id,
        templateid as template_id,

        -- strings
        key as template_name,
        description,
        audience,
        owner_team,
        delete_reason,

        -- booleans
        coalesce(deletedat is not null, false) as is_template_disabled,

        -- timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at
    from {{ source('deel_public', 'emailtemplates') }}
)

select *
from final
