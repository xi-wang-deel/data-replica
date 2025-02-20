-- int_emails.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['daily', 'emails']
) }}

with profiles_input as (
    select
        email,
        max(profile_id) as last_profile_id,
        max(last_organization_id) as last_organization_id,
        case
            when count(*) = 2 then 'client&contractor'
            when count(*) = 1 and max(profile_type) = 'client' then 'client'
            when count(*) = 1 and max(profile_type) = 'contractor' then 'contractor'
        end as profile_type,
        max(is_employee) as is_employee
    from {{ ref('int_profile') }}
    where
        email is not null
        and is_deel_employee = false
    group by 1
),

emails as (
    select *
    from {{ ref('int_email_general_info') }}
),

email_event_stats as (
    select *
    from {{ ref('int_email_event_stats') }}
),

email_templates as (
    select *
    from {{ ref('int_email_templates') }}
)

select
    pi.last_profile_id,
    e.email_id,
    e.email_source,
    e.email_address,
    split_part(e.email_address, '@', 2) as email_domain,
    e.email_template_name,
    coalesce(et.subject, et_sendgrid.subject) as email_template_subject,
    e.email_subject,
    et.description as email_template_description,
    et.audience as email_template_audience,
    et.owner_team as email_template_owner_team,
    et.criticality,
    et.event_action,
    et.delete_reason as email_template_delete_reason,

    et.is_template_disabled,
    et.is_actionable,
    et.is_mandatory,
    et.has_sensitive_information,
    e.is_transactional,
    e.email_contract_oid,
    e.email_organization_name,

    lower(e.email_address) like '%@deel.wtf%' as is_test_email,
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

    pi.last_organization_id,
    pi.profile_type,
    pi.is_employee
from emails as e
    left join email_event_stats as eed
        on e.email_id = eed.email_id
    left join email_templates as et
        on e.email_template_name = et.template_name
    left join email_templates as et_sendgrid
        on e.email_template_name = et_sendgrid.sendgrid_template_id
    left join profiles_input as pi
        on e.email_address = pi.email
