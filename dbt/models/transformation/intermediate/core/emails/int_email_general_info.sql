-- int_email_general_info.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['daily', 'emails']
) }}

select
    aws.email_id::varchar as email_id,
    'aws' as email_source,
    aws.email_created_at,
    aws.email_address,
    aws.email_template_name,
    aws.email_subject,
    true as is_transactional, -- all from AWS are transactional
    aws.email_data['contract_id']::string as email_contract_oid, -- this field is only for AWS emails
    aws.email_data['org_name']::string as email_organization_name -- this field is only for AWS emails
from {{ ref('stg_aws_emails') }} as aws

union all

select
    sd.email_id::varchar as email_id,
    'sendgrid' as email_source,
    sd.email_created_at,
    sd.email_address,
    sd.campaign_title as email_template_name,
    sd.email_subject,
    sd.is_transactional,
    null as email_contract_oid,
    null as email_organization_name
from {{ ref('stg_sendgrid_emails') }} as sd

union all

select
    hb.email_id::varchar as email_id,
    'hubspot' as email_source,
    hb.email_created_at,
    hb.email_address,
    hb.campaign_name as email_template_name,
    hb.email_subject,
    false as is_transactional, -- all from hubspot are not transactional
    null as email_contract_oid,
    null as email_organization_name
from {{ ref('stg_hubspot_emails') }} as hb

union all

select
    oe.email_id::varchar as email_id,
    'outreach' as email_source,
    oe.created_at as email_created_at,
    oe.email as email_address,
    oe.template_name as email_template_name,
    oe.subject as email_subject,
    false as is_transactional,
    null as email_contract_oid,
    null as email_organization_name
from {{ ref('stg_outreach_emails') }} as oe
