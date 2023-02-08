{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}


with base as (
    select
        u.id,
        listagg(distinct p.profile_type, ', ') within group (order by p.profile_type) as profile_type,
        max(org.organization_id) as profile_organization_id,
        listagg(distinct org.name, ', ') within group (order by org.name) as organization_name,
        min(eor.start_date) as employee_start_date
    from
        {{ source('zendesk_support', 'user') }} as u
    left join {{ ref('dim_profile') }} as p
        on u.email = p.email
    left join {{ ref('dim_organization') }} as org
        on org.organization_id = p.last_organization_id
    left join {{ ref('fact_eor_contracts') }} as eor
        on eor.employee_profile_id = p.profile_id
    where p.profile_type not in ('icp')
    and p.kyc not in ('suspected', 'rejected')
    group by 1
)

select
    u.name,
    u.id,
    u.active,
    u.alias,
    u.authenticity_token,
    u.chat_only,
    u.created_at,
    datediff('month', u.created_at, current_date()) as user_age,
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
    case
        when u.iana_time_zone = 'Etc/UTC' then 'UTC'
        else initcap(concat(split_part(u.iana_time_zone, '/', 1)))
    end as iana_time_zone,
    u.two_factor_auth_enabled,
    u.updated_at,
    u.url,
    u.verified,
    concat(initcap(concat(split_part(u.custom_agent_support_team, '_', 1), ' Support Team'))) as support_team_lead,
    case
        when u.custom_pod_affiliation = 'norah_agent' then 'norah'
        when u.custom_pod_affiliation = 'payments_agent' then 'payments'
        when u.custom_pod_affiliation = 'people_agent' then 'people'
        when u.custom_pod_affiliation = 'platform_agent' then 'platform'
        when u.custom_pod_affiliation = 'reviews_and_complaints_agent' then 'reviews and complaints'
        when u.custom_pod_affiliation = 'seniors_agent' then 'seniors'
    end as pod_affiliation,
    b.profile_type,
    b.employee_start_date,
    b.profile_organization_id,
    b.organization_name,
    case when u.role in ('agent', 'admin') then date_trunc(week, u.custom_support_cohort_date) end as agent_cohort,
    case when u.role in ('agent', 'admin') then date_trunc(week,dateadd(week, 3, u.custom_support_cohort_date)) end as agent_cohort_starting_flag
from
    {{ source('zendesk_support', 'user') }} as u
left join base as b
    on u.id = b.id ---



