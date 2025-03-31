-- stg_deel_public__email_templates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (

    select
        --IDs
        id as email_template_id,
        notification_group_id,
        emailtemplategroupid as email_template_group_id, -- DEPRECATED

        -- strings
        key as template_name,
        description,
        audience,
        owner_team,
        lower(criticality) as criticality,
        nullif(trim(event_name), 'Not Available') as event_name_cleaned,
        delete_reason,

        -- booleans
        is_disabled as is_template_disabled,
        event_name is not null as is_actionable,
        is_mandatory,
        is_data_validation_enabled,
        has_sensitive_information,
        coalesce(is_high_priority, false) as has_high_priority,

        -- timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at
    from {{ source('deel_public', 'emailtemplates') }}
    where _fivetran_deleted = false

)

select * rename (event_name_cleaned as event_name)
from final
