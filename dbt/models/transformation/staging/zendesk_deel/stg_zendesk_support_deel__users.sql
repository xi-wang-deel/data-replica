-- stg_zendesk_support_deel__users.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

/*
Below are the list of automation users.
Automation users are 'fake' users on Zendesk that trigger automations.
 */
{% set automation_users_list =
    ('-1',
    '9663047298449',
    '9673283190289',
    '7751782023185',
    '387334646758',
    '190151025703',
    '4957301690897',
    '384010408438')
%}

with

zd_users as (
    select

        -- IDs
        u.id as user_id,
        u.custom_role_id,
        u.external_id,
        u.locale_id,
        u.organization_id,
        nullif(u.custom_slack_id, '#N/A') as slack_user_id,

        -- Strings
        u.name,
        u.alias,
        u.authenticity_token,
        u.details,
        u.email,
        replace(replace(u.email, '+zendesk', ''), '-zendesk', '') as standarized_deel_email,
        u.locale,
        u.notes,
        u.phone,
        u.remote_photo_url,
        iff(u.role = 'agent' or u.custom_agent_support_team is not null, 'agent', u.role) as role,
        u.signature,
        u.ticket_restriction,
        u.time_zone,
        u.iana_time_zone as iana_standard_timezone,
        case
            when u.iana_time_zone = 'Etc/UTC' then 'UTC'
            else initcap(concat(split_part(u.iana_time_zone, '/', 1)))
        end as iana_time_zone,
        u.url,
        concat(initcap(concat(split_part(u.custom_agent_support_team, '_', 1), ' Support Team'))) as support_team_lead,
        replace(split_part(u.custom_pod_affiliation, '_agent', 1), '_', ' ') as pod_affiliation,

        -- Numerics
        datediff('month', u.created_at, current_date()) as user_age,

        -- Booleans
        u.active as is_active,
        u.chat_only as is_chat_only,
        u.suspended as is_suspended,
        u.moderator as is_moderator,
        u.only_private_comments as has_only_private_comments,
        u.restricted_agent as is_restricted_agent,
        u.shared as is_shared,
        u.shared_agent as is_shared_agent,
        u.two_factor_auth_enabled as has_two_factor_auth_enabled,
        u.verified as is_verified,
        iff(u.id in {{ automation_users_list }}, true, false) as is_automation_user,

        -- Dates
        case when u.role in ('agent', 'admin') then date_trunc(week, u.custom_support_cohort_date) end as agent_cohort,
        case when u.role in ('agent', 'admin') then date_trunc(week, dateadd(week, 4, u.custom_support_cohort_date)) end
            as agent_cohort_starting_flag,

        -- Timestamps
        u.created_at,
        u.last_login_at,
        u.updated_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'user') }} as u -- to be replaced by snapshots when live in prod. Wont use active macro only, cause we need to keep records of deleted agents
),

system_user as ( -- CTE to create system user with -1 as the ID
/*
    In tickets field history, when a value is updated by the system, the user id field is -1.
    This CTE creates a record for this user and calls it "system"
    */
    select
        -1 as user_id,
        null as custom_role_id,
        null as external_id,
        null as locale_id,
        null as organization_id,
        null as slack_user_id,

        -- Strings
        'System' as name,
        null as alias,
        null as authenticity_token,
        null as details,
        null as email,
        null as standarized_deel_email,
        null as locale,
        null as notes,
        null as phone,
        null as remote_photo_url,
        'system' as role,
        null as signature,
        null as ticket_restriction,
        null as time_zone,
        null as iana_standard_timezone,
        null as iana_time_zone,
        null as url,
        null as support_team_lead,
        null as pod_affiliation,

        -- Numerics
        null as user_age,

        -- Booleans
        true as is_active,
        null as is_chat_only,
        null as is_suspended,
        null as is_moderator,
        true as has_only_private_comments,
        null as is_restricted_agent,
        null as is_shared,
        null as is_shared_agent,
        null as has_two_factor_auth_enabled,
        null as is_verified,
        true as is_automation_user,

        -- Dates
        null as agent_cohort,
        null as agent_cohort_starting_flag,

        -- Timestamps
        null as created_at,
        null as last_login_at,
        null as updated_at

        -- Semi-structured data
),

final as (
    select * from zd_users
    union all
    select * from system_user
)

select *
from final
