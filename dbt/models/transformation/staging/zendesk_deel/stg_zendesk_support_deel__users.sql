-- stg_zendesk_support_deel__users.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        u.id as user_id,
        u.custom_role_id,
        u.external_id,
        u.locale_id,
        u.organization_id,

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
        case
            when u.iana_time_zone = 'Etc/UTC' then 'UTC'
            else initcap(concat(split_part(u.iana_time_zone, '/', 1)))
        end as iana_time_zone,
        u.url,
        concat(initcap(concat(split_part(u.custom_agent_support_team, '_', 1), ' Support Team'))) as support_team_lead,
        case
            when u.custom_pod_affiliation = 'norah_agent' then 'norah'
            when u.custom_pod_affiliation = 'payments_agent' then 'payments'
            when u.custom_pod_affiliation = 'people_agent' then 'people'
            when u.custom_pod_affiliation = 'platform_agent' then 'platform'
            when u.custom_pod_affiliation = 'reviews_and_complaints_agent' then 'reviews and complaints'
            when u.custom_pod_affiliation = 'seniors_agent' then 'seniors'
        end as pod_affiliation,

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

        -- Dates
        case when u.role in ('agent', 'admin') then date_trunc(week, u.custom_support_cohort_date) end as agent_cohort,
        case when u.role in ('agent', 'admin') then date_trunc(week,dateadd(week, 3, u.custom_support_cohort_date)) end as agent_cohort_starting_flag,

        -- Timestamps
        u.created_at,
        u.last_login_at,
        u.updated_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'user') }} as u -- to be replaced by snapshots when live in prod. Wont use active macro only, cause we need to keep records of deleted agents
)

select *
from final
