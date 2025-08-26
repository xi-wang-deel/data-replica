-- fact_emails.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['daily', 'emails']
) }}

with emails as (

    select *
    from {{ ref('int_emails') }}

),

action_completions as (

    select *
    from {{ ref('int_email_action_completions') }}

),

final as (

    select
        -- IDs
        emails.email_id,
        emails.email_contract_oid,
        emails.user_id,
        emails.last_profile_id,
        emails.last_organization_id,

        -- Strings
        emails.email_source,
        emails.email_address,
        emails.email_domain,
        emails.email_template_name,
        emails.email_template_subject,
        emails.email_subject,
        emails.profile_category,
        emails.profile_type,
        emails.email_organization_name,
        emails.email_template_description,
        emails.email_template_audience,
        emails.email_template_owner_team,
        emails.category,
        emails.criticality,
        emails.event_name,
        emails.email_template_delete_reason,

        -- Booleans
        emails.is_test_email,
        emails.is_transactional,
        emails.is_actionable,
        emails.is_template_disabled,
        emails.is_mandatory,
        emails.has_sensitive_information,
        emails.is_employee,
        emails.is_recipient_deel,
        emails.has_sent,
        emails.has_delivered,
        emails.has_opened,
        emails.has_clicked,
        emails.has_bounced,
        emails.has_rendered_failure,
        emails.has_complaint,
        coalesce(action_completions.has_action_completed_60_mins, false) as has_action_completed_60_mins,

        emails.email_sent_at,
        emails.email_delivered_at,
        emails.email_opened_at,
        emails.email_clicked_at,
        emails.email_bounced_at,
        emails.email_rendering_failure_at,
        emails.email_complaint_at,
        action_completions.action_completed_at
    from emails
        left join action_completions
            on emails.email_id = action_completions.email_id

)

select *
from final
