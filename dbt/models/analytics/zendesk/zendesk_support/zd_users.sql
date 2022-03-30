{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}


select distinct
    u.name,
    u.id,
    u.active,
    u.alias,
    u.authenticity_token,
    u.chat_only,
    u.created_at,
    u.custom_role_id,
    u.details,
    u.email,
    u.external_id,
    u.last_login_at,
    u.locale,
    u.locale_id,
    u.moderator,
    u.notes,
    u.only_private_comments,
    u.organization_id,
    u.phone,
    u.remote_photo_url,
    u.restricted_agent,
    u.role,
    u.shared,
    u.shared_agent,
    u.suspended,
    u.signature,
    u.ticket_restriction,
    u.time_zone,
    u.two_factor_auth_enabled,
    u.updated_at,
    u.url,
    u.verified,
    concat(initcap(concat(split_part(u.custom_agent_support_team, '_', 1), ' Support Team'))) as support_team_lead,
    case
        when u.role = 'agent' then null
        when p.is_employee in ('true') then 'employee'
        else p.profile_type
    end as profile_type,
    case
        when u.role = 'agent' then null
        else org.organization_id
    end as profile_organization_id,
    case
        when u.role = 'agent' then null
        else org.name
    end as organization_name
from
     {{ source('zendesk_support', 'user') }} as u
left join {{ active_snapshot('profile_snapshot') }} as p
        on u.email = p.email
left join {{ active_snapshot('teams_snapshot') }} as te
        on te.team_id = p.last_team_id
left join {{ active_snapshot('organizations_snapshot') }} as org
        on org.organization_id = te.organization_id
where p.profile_type not in ('icp')




