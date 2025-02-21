--zendesk_support_deel__users

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk',
    tags = ['zendesk_support']
) }}

with final as (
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
        u.last_created_profile_type as profile_type,
        u.worker_type,
        u.profile_type as profile_type_list,
        u.organization_name,
        u.agent_department as assignee_department,
        u.agent_direct_manager_email as assignee_direct_manager_email,
        u.agent_direct_manager_name as assignee_direct_manager_name,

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
)

select *
from final
