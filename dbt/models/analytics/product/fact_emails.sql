{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with

emails as (
    select *
    from {{ ref('aws_emails') }}
),

email_events as (
    select *
    from {{ ref('aws_email_events') }}
),

email_templates as (
    select *
    from {{ ref('aws_email_templates') }}
),

email_event_type_counts as (
    select
        email_id,
        event_type,
        email_timestamp,

        -- Each email_id has only one email_timestamp, aggregation on it will not duplicate
        count(*) as event_type_count,
        min(event_created_at) as event_type_created_at
    from email_events
    group by 1,2,3
),

employee_emails as (
    select distinct
        du.email,
        dp.is_employee
    from {{ ref('dim_user') }} du
    left join {{ ref('dim_profile') }} dp on dp.user_id = du.user_Id
    where dp.is_employee = 'true'
),

email_event_dimensions as (
    select
        email_id,

        -- Boolean flags if the event has happened for the email
        boolor_agg(event_type = 'Send') as has_sent,
        boolor_agg(event_type = 'Delivery') as has_delivered,
        boolor_agg(event_type = 'Open') as has_opened,
        boolor_agg(event_type = 'Click') as has_clicked,
        boolor_agg(event_type = 'Bounce') as has_bounced,
        boolor_agg(event_type = 'Rendering Failure') as has_rendered_failure,
        boolor_agg(event_type = 'Complaint') as has_complaint,

        -- Timestamp for each event when they happened first
        -- For the Send event, use email timestamp, not event created_at
        min(case when event_type = 'Send' then email_timestamp end) as email_sent_at,
        min(case when event_type = 'Delivery' then event_type_created_at end) as email_delivered_at,
        min(case when event_type = 'Open' then event_type_created_at end) as email_opened_at,
        min(case when event_type = 'Click' then event_type_created_at end) as email_clicked_at,
        min(case when event_type = 'Bounce' then event_type_created_at end) as email_bounced_at,
        min(case when event_type = 'Rendering Failure' then event_type_created_at end) as email_rendering_failure_at,
        min(case when event_type = 'Complaint' then event_type_created_at end) as email_complaint_at
    from email_event_type_counts
    group by 1
)

select
    e.email_id,
    e.email_address,
    e.email_template_name,
    coalesce(et.subject, et_sendgrid.subject) as email_template_subject,
    e.email_subject,
    e.email_data,
    e.other_recipients,

    coalesce(eed.has_sent, true) as has_sent,
    eed.has_delivered,
    eed.has_opened,
    eed.has_clicked,
    eed.has_bounced,
    eed.has_rendered_failure,
    eed.has_complaint,

    coalesce(eed.email_sent_at, e.email_created_at) as email_sent_at,
    eed.email_delivered_at,
    eed.email_opened_at,
    eed.email_clicked_at,
    eed.email_bounced_at,
    eed.email_rendering_failure_at,
    eed.email_complaint_at,
    ee.is_employee
from emails as e
left join email_event_dimensions as eed
    on e.email_id = eed.email_id
left join email_templates as et
    on e.email_template_name = et.template_name
left join email_templates as et_sendgrid
    on e.email_template_name = et_sendgrid.sendgrid_template_id
left join employee_emails ee on ee.email = e.email_address

