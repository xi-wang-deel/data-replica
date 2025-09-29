--int_zendesk_support_deel__users.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with zd_users as (
    select *
    from {{ ref('stg_zendesk_support_deel__users') }}
),

slack_users as (
    select *
    from {{ ref('stg_slack_deel__users') }}
),

org_chart as (
    select *
    from {{ ref('int_deel_hr_deel_org_chart') }}
),

profiles as (
    select
        *,
        iff(is_employee = true and profile_type like '%contractor%', replace(profile_type, 'contractor', 'eor_employee'), profile_type)
            as profile_type_base
    from {{ ref('stg_deel_public__profile') }}
),
-- Removed standalone HRIS CTE; source HRIS start date in zd_email_admin_data to keep a single join spine

group_members as (
    select
        gm.user_id,
        listagg(distinct gm.group_id, ', ') within group (order by gm.group_id) as group_ids,
        listagg(distinct g.name, ', ') within group (order by g.name) as group_names,
        listagg(distinct g.group_category, ', ') within group (order by g.group_category) as group_categories
    from
        {{ ref('stg_zendesk_support_deel__groups_members') }} as gm
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on gm.group_id = g.group_id
    group by 1
),

zd_email_admin_data as (
    select
        u.user_id,
        listagg(distinct p.profile_type_base, ', ') within group (order by p.profile_type_base) as profile_type_list,
        max(iff(coalesce(profile_pt.tag_name, contract_pt.tag_name) = 'vip eor', true, false)) as is_profile_tagged_in_admin_as_vip_eor,
        max(iff(coalesce(profile_pt.tag_name, contract_pt.tag_name) = 'expedite', true, false)) as is_profile_tagged_in_admin_as_expedite,
        max(org.organization_id) as profile_organization_id,
        listagg(distinct org.name, ', ') within group (order by org.name) as organization_name,
        min(hris.start_date) as employee_start_date,
        min(iff(hris.hris_profile_id is not null, true, false)) as is_employee,
        max_by(p.profile_type_base, p.created_at) as last_created_profile_type,
        max_by(p.profile_type_base, case when p.kyc != 'rejected' then p.created_at end) as last_created_profile_type_excl_rejected,
        count(distinct p.profile_type_base) as count_profile_types

    from
        zd_users as u
        left join profiles as p
            on lower(u.email) = lower(p.email)
        left join {{ ref('int_eor_contracts') }} as eor
            on p.profile_id = eor.worker_profile_id
        left join {{ ref('product_admin_tags') }} as profile_pt
            on p.profile_id = profile_pt.profile_id
        left join {{ ref('product_admin_tags') }} as contract_pt
            on eor.contract_id = contract_pt.contract_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on p.last_organization_id = org.organization_id
        left join {{ ref('int_hris_profiles') }} as hris
            on lower(p.email) = lower(hris.work_email)
    where
        p.profile_type not in ('icp')
    group by all
),

final as (
    select

    -- IDs
        u.user_id,
        u.custom_role_id,
        u.external_id,
        u.locale_id,
        u.organization_id,
        ad.profile_organization_id,
        coalesce(u.slack_user_id, su.slack_user_id) as slack_user_id,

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
        u.url,
        u.support_team_lead,
        u.pod_affiliation,
        ad.profile_type_list,
        case
            when ad.count_profile_types < 2
                then ad.last_created_profile_type
            when contains(ad.profile_type_list, 'client')
                then 'client'
            else ad.last_created_profile_type_excl_rejected
        end as profile_type,
        case
            when ad.count_profile_types is null or ad.count_profile_types < 1
                then 'no_profiles'
            when ad.count_profile_types < 2
                then '1_profile_type'
            when contains(ad.profile_type_list, 'client')
                then 'contains_client'
            else 'most_recent_non_rejected'
        end as profile_type_logic,
        case
            when profile_type in ('client', 'client_temporary') then 'client'
            when profile_type = 'deel' then 'deel_internal'
            when profile_type = 'direct_employee' then 'gp'
            when profile_type = 'hris_direct_employee' then 'hris_direct_employee'
            when profile_type = 'eor_employee' then 'eor'
            when profile_type = 'peo_employee' then 'peo_employee'
            when profile_type = 'contractor' then 'ic'
        end as worker_type,
        ad.is_profile_tagged_in_admin_as_vip_eor,
        ad.is_profile_tagged_in_admin_as_expedite,
        ad.organization_name,
        g.group_names,
        g.group_categories,
        g.group_ids,
        su.time_zone as slack_user_timezone,
        orga.department as agent_department,
        orga.manager_deel_work_email as agent_direct_manager_email,
        orga.manager_name as agent_direct_manager_name,

        -- Numerics
        u.user_age,
        su.utc_offset_hours as slack_user_utc_offset_hours,
        ad.count_profile_types,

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

        -- Dates
        case when u.role in ('agent', 'admin') then date_trunc(week, ad.employee_start_date) end as agent_cohort,
        case when u.role in ('agent', 'admin') then date_trunc(week, dateadd(week, 4, ad.employee_start_date)) end as agent_cohort_starting_flag,
        ad.employee_start_date,

        -- Timestamps
        u.created_at,
        u.last_login_at,
        u.updated_at

    -- Semi-structured data


    from
        zd_users as u
        left join zd_email_admin_data as ad
            on u.user_id = ad.user_id
        left join group_members as g
            on u.user_id = g.user_id
        left join slack_users as su
            on u.email = su.profile_email
        left join org_chart as orga
            on u.standarized_deel_email = orga.deel_work_email
-- no extra HRIS join here; employee_start_date is already populated in ad
)

select *
from final
