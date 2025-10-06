-- stg_deel_public__email_templates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with email_templates as (

    select *
    from {{ source('deel_public_stream', 'emailtemplates') }}
    where "_meta/op" != 'd'

),

audience_extracted as (

    select
        t.id,
        listagg(lower(f.value::string), ', ') within group (order by f.value::string) as audiences
    from email_templates as t,
        lateral flatten(input => t.audience) as f
    group by 1

),

final as (

    select
        --IDs
        email_templates.id as email_template_id,
        email_templates.notification_group_id,
        email_templates.owner_id,
        -- email_templates.emailtemplategroupid as email_template_group_id, -- DEPRECATED

        -- strings
        email_templates.key as template_name,
        email_templates.description,
        nullif(email_templates.subject, '') as email_subject,
        {{ fivetran_estuary_variant_mapping('email_templates.audience') }} as audience,
        nullif(email_templates.audience_details, '') as audience_details,
        lower(email_templates.owner_team_old) as owner_team,
        lower(email_templates.criticality) as criticality,
        nullif(trim(email_templates.event_name), 'Not Available') as event_name_cleaned,
        null as delete_reason,  -- DEPRECATED
        iff(email_templates.is_disabled = true, 'disabled', 'enabled') as template_status,
        audience_extracted.audiences,

        -- booleans
        email_templates.is_disabled as is_template_disabled,
        email_templates.event_name is not null as is_actionable,
        email_templates.is_mandatory,
        email_templates.is_data_validation_enabled_old as is_data_validation_enabled,
        email_templates.has_sensitive_information,
        coalesce(email_templates.is_high_priority, false) as has_high_priority,

        -- timestamps
        email_templates.createdat::timestamp_tz as created_at,
        email_templates.updatedat::timestamp_tz as updated_at,
        null as deleted_at
    from email_templates
        left join audience_extracted
            on email_templates.id = audience_extracted.id

)

select * rename (event_name_cleaned as event_name)
from final
