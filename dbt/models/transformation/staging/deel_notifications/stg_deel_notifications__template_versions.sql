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
        {{ fivetran_estuary_variant_mapping('channels') }} as channels_cleaned,
        * exclude (channels)
    from {{ source('deel_notifications_stream', 'template_versions') }}
    where "_meta/op" != 'd'

),

channels_per_version as (  -- one row per version with normalized channel list

    select
        v.id as template_version_id,
        array_to_string(
            array_agg(
                distinct
                case f.value::string
                    when 'IN_APP_NOTIFICATION' then 'in-app'
                    when 'PUSH_NOTIFICATION' then 'mobile push'
                    when 'INSTANT_EMAIL_NOTIFICATION' then 'email'
                    when 'SLACK_NOTIFICATION' then 'slack'
                    else lower(f.value::string)
                end
            ) within group (
                order by
                    case f.value::string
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
        lateral flatten(input => v.channels_cleaned, outer => true) as f   -- keep versions even if channels is NULL
    group by 1
),

final as (

    select
        versions.id as template_version_id,
        versions.template_id,

        versions.title as template_title,
        versions.email_subject,
        lower(versions.status) as version_status,
        channels.channels,
        versions.in_app_message,
        versions.in_app_cta_link,

        row_number() over (
            partition by versions.template_id
            order by versions.created_at
        ) as version_number,

        versions.is_enabled as is_current_version,

        versions.created_at::timestamp_tz as version_created_at,
        versions.updated_at::timestamp_tz as version_updated_at
    from versions
        left join channels_per_version as channels
            on versions.id = channels.template_version_id

)

select *
from final
