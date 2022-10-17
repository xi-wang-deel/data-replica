{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "emails",
    tags = ["daily", "emails"]
) }}

select
    aws.email_id::varchar as email_id,
    'aws' as email_source,
    aws.email_created_at,
    aws.email_address,
    aws.email_template_name,
    aws.email_subject,
    aws.other_recipients,
    true as is_transactional -- all from AWS are transactional
from {{ ref('stg_aws_emails') }} aws

union all

select
    sd.email_id::varchar as email_id,
    'sendgrid' as email_source,
    sd.email_created_at,
    sd.email_address,
    sd.campaign_title as email_template_name,
    sd.email_subject,
    null as other_recipients,
    sd.is_transactional
from {{ ref('stg_sendgrid_emails') }} sd

union all

select
    hb.email_id::varchar as email_id,
    'hubspot' as email_source,
    hb.email_created_at,
    hb.email_address,
    hb.campaign_name as email_template_name,
    hb.email_subject,
    null as other_recipients,
    false as is_transactional -- all from hubspot are not transactional
from {{ ref('stg_hubspot_emails') }} hb

union all

select
    oe.email_id::varchar as email_id,
    'outreach' as email_source,
    oe.created_at as email_created_at,
    oe.mailbox_address as email_address,
    oe.template_name as email_template_name,
    oe.subject as email_subject,
    null as other_recipients,
    false as is_transactional
from {{ ref('stg_outreach_emails') }} oe