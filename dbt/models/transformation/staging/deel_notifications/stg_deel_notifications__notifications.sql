-- stg_deel_notifications__notifications

{{
  config(
    materialized = 'view',
    schema = 'deel_notifications',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id as notification_id,
        template_version_id,
        profile_id,
        organization_id,

        lower(trim(recipient)) as recipient_email,
        case channel
            when 'IN_APP_NOTIFICATION' then 'in app'
            when 'PUSH_NOTIFICATION' then 'mobile push'
            when 'INSTANT_EMAIL_NOTIFICATION' then 'instant email'
            when 'SLACK_NOTIFICATION' then 'slack'
            else lower(channel) -- fallback if a new type appears
        end as channel,

        recipient_email like any ('%deel.com%', '%letsdeel.co%') as is_recipient_deel,

        scheduled_at as notification_scheduled_at,
        sent_at as notification_sent_at,
        seen_at as notification_seen_at,
        created_at as notification_created_at,
        updated_at as notification_updated_at,

        parameters,
        email_options
    from {{ source('deel_notifications_stream', 'notifications') }}
    where
        "_meta/op" != 'd'
        and recipient_email not like '%@deel.wtf%'  -- exclude test emails
        and recipient_email != 'notif.deel@outlook.com'

)

select *
from final
