-- stg_deel_notifications__template_versions

{{
  config(
    materialized = 'view',
    schema = 'deel_notifications',
    tags = ['bi_daily']
  )
}}

with versions as (

    select *
    from {{ source('deel_notifications', 'template_versions') }}
    where
        _fivetran_deleted = false
        and is_enabled = true

),

channels_extracted as (

    select
        v.template_id,
        array_to_string(
            array_agg(
                case f.value::string
                    when 'IN_APP_NOTIFICATION' then 'in-app'
                    when 'PUSH_NOTIFICATION' then 'mobile push'
                    when 'INSTANT_EMAIL_NOTIFICATION' then 'email'
                    when 'SLACK_NOTIFICATION' then 'slack'
                    else lower(f.value::string)
                end
            ) within group (
                order by case f.value::string
                    when 'IN_APP_NOTIFICATION' then 'in-app'
                    when 'PUSH_NOTIFICATION' then 'mobile push'
                    when 'INSTANT_EMAIL_NOTIFICATION' then 'email'
                    when 'SLACK_NOTIFICATION' then 'slack'
                    else lower(f.value::string)
                end
            ),
            ', '
        ) as channels
    from versions as v,
        lateral flatten(input => v.channels) as f
    group by 1

),

final as (

    select
        versions.id as template_version_id,
        versions.template_id,

        versions.title as template_title,
        lower(versions.status) as template_status,
        lower(versions.notification_type) as delivery_type,
        channel.channels,
        versions.in_app_message,
        versions.in_app_cta_link,

        versions.created_at,
        versions.updated_at
    from versions
        left join channels_extracted as channel on versions.template_id = channel.template_id

)

select *
from final
