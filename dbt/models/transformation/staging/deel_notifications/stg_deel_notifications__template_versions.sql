-- stg_deel_notifications__template_versions

{{
  config(
    materialized = 'view',
    schema = 'deel_notifications',
    tags = ['bi_daily']
  )
}}

with versions as (

    select
        {{ fivetran_estuary_variant_mapping('channels') }} as channels,
        * exclude (channels)
    from {{ source('deel_notifications_stream', 'template_versions') }}
    where
        "_meta/op" != 'd'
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
        versions.email_subject,
        lower(versions.status) as template_status,
        -- removed from source
        null::varchar as delivery_type,
        channel.channels,
        versions.in_app_message,
        versions.in_app_cta_link,

        versions.is_enabled,

        versions.created_at::timestamp_tz as created_at,
        versions.updated_at::timestamp_tz as updated_at
    from versions
        left join channels_extracted as channel on versions.template_id = channel.template_id

)

select *
from final
