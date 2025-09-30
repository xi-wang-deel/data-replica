-- stg_deel_notifications__templates

{{
  config(
    materialized = 'view',
    schema = 'deel_notifications',
    tags = ['bi_daily']
  )
}}

with templates as (

    select
        {{ fivetran_estuary_variant_mapping('audience') }} as audience,
        * exclude (audience)
    from {{ source('deel_notifications_stream', 'templates') }}
    where "_meta/op" != 'd'

),

audience_extracted as (

    select
        t.id as template_id,
        listagg(lower(f.value::string), ', ') within group (order by f.value::string) as audiences
    from templates as t,
        lateral flatten(input => t.audience) as f
    group by 1

),

final as (

    select
        templates.id as template_id,
        templates.notification_group_id,
        templates.created_by,
        templates.owner_id,

        templates.slug as template_name,
        lower(trim(templates.description)) as template_description,
        lower(templates.status) as template_status,
        lower(templates.criticality) as criticality,
        lower(templates.notification_type) as delivery_type,
        lower(templates.trigger_type) as trigger_type,
        nullif(trim(lower(templates.trigger_details)), '') as trigger_details,
        nullif(nullif(trim(templates.event_name), ''), 'Not Available') as event_name_cleaned,
        audience.audiences,
        nullif(trim(templates.audience_details), '') as audience_details,

        templates.is_enabled,
        nullif(trim(templates.event_name), '') is not null as is_actionable,
        templates.is_mandatory,
        templates.is_digestible,
        templates.is_deel_specific,
        templates.has_sensitive_information,

        templates.created_at::timestamp_tz as template_created_at,
        templates.updated_at::timestamp_tz as template_updated_at
    from templates
        left join audience_extracted as audience on templates.id = audience.template_id

)

select * rename (event_name_cleaned as event_name)
from final
