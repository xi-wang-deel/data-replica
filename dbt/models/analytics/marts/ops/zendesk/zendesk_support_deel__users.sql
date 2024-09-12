--zendesk_support_deel__users

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

select

    -- IDs
    u.user_id,
    u.custom_role_id,
    u.external_id,
    u.locale_id,
    u.organization_id,
    u.profile_organization_id,
    u.slack_user_id,

    -- Strings
    u.name,
    u.alias,
    u.authenticity_token,
    u.details,
    u.email,
    u.standarized_deel_email,
    u.locale,
    u.notes,
    u.phone,
    u.remote_photo_url,
    u.role,
    u.signature,
    u.ticket_restriction,
    u.time_zone,
    u.iana_time_zone,
    u.iana_standard_timezone,
    u.slack_user_timezone,
    u.slack_user_utc_offset_hours,
    u.url,
    u.support_team_lead,
    u.pod_affiliation,
    u.profile_type,
    u.organization_name,
    orga.department as assignee_department,
    orga.manager_deel_work_email as assignee_direct_manager_email,
    orga.manager_name as assignee_direct_manager_name,

    -- Numerics
    u.user_age,

    -- Booleans
    u.is_active,
    u.is_chat_only,
    u.is_suspended,
    u.is_moderator,
    u.has_only_private_comments,
    u.is_restricted_agent,
    u.is_shared,
    u.is_shared_agent,
    u.has_two_factor_auth_enabled,
    u.is_verified,
    u.is_profile_tagged_in_admin_as_vip_eor,
    u.is_profile_tagged_in_admin_as_expedite,

    -- Dates
    u.agent_cohort,
    u.agent_cohort_starting_flag,
    u.employee_start_date,

    -- Timestamps
    u.created_at,
    u.last_login_at,
    u.updated_at

    -- Semi-structured data


from
    {{ ref('int_zendesk_support_deel__users') }} as u
    left join {{ ref('int_deel_engage_deel_org_chart') }} as orga
        on u.standarized_deel_email = orga.deel_work_email
