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

        -- strings
        key as template_name,
        description,
        audience,
        owner_team,
        lower(criticality) as criticality,
        null as event_name,  -- temporary change against column renaming in the source
        delete_reason,

        -- booleans
        is_disabled as is_template_disabled,
        is_actionable,
        is_mandatory,
        has_sensitive_information,

        -- timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at
    from {{ source('deel_public', 'emailtemplates') }}
    where _fivetran_deleted = false

)

select *
from final
