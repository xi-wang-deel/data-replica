{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "platform",
    tags = ["daily", "emails"]
) }}

select
    aws.email_id::varchar as email_id,
    'aws' as email_source,
    aws.has_sent,
    aws.has_delivered,
    aws.has_opened,
    aws.has_clicked,
    aws.has_bounced,
    aws.has_rendered_failure,
    aws.has_complaint,

    aws.email_sent_at,
    aws.email_delivered_at,
    aws.email_opened_at,
    aws.email_clicked_at,
    aws.email_bounced_at,
    aws.email_rendering_failure_at,
    aws.email_complaint_at
from {{ ref('stg_aws_email_event_stats') }} aws

union all

select
    sd.sg_message_id::varchar as email_id,
    'sendgrid' as email_source,
    sd.has_sent,
    sd.has_delivered,
    sd.has_opened,
    sd.has_clicked,
    sd.has_bounced,
    null as has_rendered_failure,
    null as has_complaint,

    sd.email_sent_at,
    sd.email_delivered_at,
    sd.email_opened_at,
    sd.email_clicked_at,
    sd.email_bounced_at,
    null as email_rendering_failure_at,
    null as email_complaint_at
from {{ ref('stg_sendgrid_email_event_stats') }} sd

union all

select
    hb.email_id::varchar as email_id,
    'hubspot' as email_source,
    hb.has_sent,
    hb.has_delivered,
    hb.has_opened,
    hb.has_clicked,
    hb.has_bounced,
    null as has_rendered_failure,
    null as has_complaint,

    hb.email_sent_at,
    hb.email_delivered_at,
    hb.email_opened_at,
    hb.email_clicked_at,
    hb.email_bounced_at,
    null as email_rendering_failure_at,
    null as email_complaint_at
from {{ ref('stg_hubspot_email_event_stats') }} hb

union all

select
    oe.email_id::varchar as email_id,
    'outreach' as email_source,
    oe.has_sent,
    oe.has_delivered,
    oe.has_opened,
    oe.has_clicked,
    oe.has_bounced,
    null as has_rendered_failure,
    null as has_complaint,

    oe.email_sent_at,
    oe.email_delivered_at,
    oe.email_opened_at,
    oe.email_clicked_at,
    oe.email_bounced_at,
    null as email_rendering_failure_at,
    null as email_complaint_at
from {{ ref('stg_outreach_email_event_stats') }} oe

