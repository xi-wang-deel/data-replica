-- int_emails.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['daily', 'emails']
) }}

with emails as (
    select
        email_id,
        email_contract_oid,
        email_organization_name,
        email_source,
        email_address,
        split_part(email_address, '@', 2) as email_domain,
        email_template_name,
        email_subject,
        is_transactional,
        lower(email_address) like '%@deel.wtf%' or email_address = 'notif.deel@outlook.com' as is_test_email,
        lower(email_address) like any ('%deel.com%', '%letsdeel.co%') as is_recipient_deel,
        email_created_at
    from {{ ref('int_email_general_info') }}
),

email_events as (
    select
        email_id,
        has_sent,
        has_delivered,
        has_opened,
        has_clicked,
        has_bounced,
        has_rendered_failure,
        has_complaint,
        email_sent_at,
        email_delivered_at,
        email_opened_at,
        email_clicked_at,
        email_bounced_at,
        email_rendering_failure_at,
        email_complaint_at
    from {{ ref('int_email_event_stats') }}
),

email_templates as (
    select
        template_id,
        template_name,
        email_subject as subject,
        template_description as email_template_description,
        audiences as email_template_audience,
        owner_team as email_template_owner_team,
        template_category as category,
        criticality,
        event_name,
        null as email_template_delete_reason,  -- no longer exists
        null as is_template_disabled,  -- no longer exists
        is_actionable,
        is_mandatory,
        has_sensitive_information
    from {{ ref('int_notification_template_versions') }}
    where
        channels like '%email%'
        and is_current_version = true
    qualify row_number() over (  -- additional guard against multiple trues
        partition by template_id
        order by version_created_at desc
    ) = 1
),

profiles as ( -- latest profile per email with combined profile types (e.g. client, contractor)
    select *
    from (
        select
            email,
            user_id,
            profile_id as last_profile_id,
            last_organization_id,
            is_employee,
            listagg(distinct profile_type, ', ') within group (order by profile_type)
                over (partition by email) as profile_type,
            listagg(distinct profile_category, ', ') within group (order by profile_category)
                over (partition by email) as profile_category,
            row_number() over (partition by email order by created_at desc) as rn
        from {{ ref('int_profile') }}
        where
            email is not null
            and is_deel_employee = false
    )
    where rn = 1
),

final as (
    select
        -- IDs
        emails.email_id,
        emails.email_contract_oid,
        profiles.user_id,
        profiles.last_profile_id,
        profiles.last_organization_id,

        -- Strings
        emails.email_source,
        emails.email_address,
        emails.email_domain,
        emails.email_template_name,
        email_templates.subject as email_template_subject,
        emails.email_subject,
        profiles.profile_category,
        profiles.profile_type,
        emails.email_organization_name,
        email_templates.email_template_description,
        email_templates.email_template_audience,
        email_templates.email_template_owner_team,
        email_templates.category,
        email_templates.criticality,
        email_templates.event_name,
        email_templates.email_template_delete_reason,

        -- Booleans
        emails.is_test_email,
        emails.is_transactional,
        emails.is_recipient_deel,
        email_templates.is_actionable,
        email_templates.is_template_disabled,
        email_templates.is_mandatory,
        email_templates.has_sensitive_information,
        profiles.is_employee,
        coalesce(email_events.has_sent, true) as has_sent,
        email_events.has_delivered,
        email_events.has_opened,
        email_events.has_clicked,
        email_events.has_bounced,
        email_events.has_rendered_failure,
        email_events.has_complaint,

        coalesce(email_events.email_sent_at, emails.email_created_at) as email_sent_at,
        email_events.email_delivered_at,
        email_events.email_opened_at,
        email_events.email_clicked_at,
        email_events.email_bounced_at,
        email_events.email_rendering_failure_at,
        email_events.email_complaint_at

    from emails
        left join email_events
            on emails.email_id = email_events.email_id
        left join email_templates
            on emails.email_template_name = email_templates.template_name
        left join profiles
            on emails.email_address = profiles.email

)

select *
from final
