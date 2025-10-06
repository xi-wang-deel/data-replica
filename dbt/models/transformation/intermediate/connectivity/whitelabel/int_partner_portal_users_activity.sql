-- int_partner_portal_users_activity

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily'],
  )
}}

with partner_portal_users as (

    select
        agreements.organization_id,
        profiles.profile_id,
        profiles.role,
        profiles.department,
        profiles.job_title,
        agreements.partner_portal_enabled_at
    from {{ ref('stg_deel_public__partner_portal_agreements') }} as agreements
        inner join {{ ref('stg_deel_public__organization_profiles') }} as profiles
            on agreements.organization_id = profiles.organization_id
    where
        agreements.is_partner_portal_enabled = true
        and profiles.role in (
            'ORGANIZATION_ADMIN',
            'PARTNER_PORTAL_RESELLER',
            'PARTNER_PORTAL_ACCOUNTANT',
            'PARTNER_PORTAL_MANAGER'
        )

),

partner_portal_pageviews as (

    select
        event_uuid,
        profile_id,
        user_id,
        page_url,
        page_path,
        event_at
    from {{ ref('int_amplitude_events') }}
    where
        event_type = 'Page View'
        and page_path = '/partner-portal/homepage'  -- only include homepage views
        and is_deel_internal is distinct from true  -- exclude Deel internal events
        and event_at::date >= '2025-05-01'  -- minimum available date

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['users.organization_id', 'users.profile_id', 'page_views.event_uuid']) }} as unique_key,
        users.organization_id,
        users.profile_id,
        page_views.event_uuid,

        users.role,
        users.department,
        users.job_title,

        page_views.event_uuid is not null as is_active,

        page_views.page_path,
        page_views.page_url,
        users.partner_portal_enabled_at,
        page_views.event_at
    from partner_portal_users as users
        left join partner_portal_pageviews as page_views
            on users.profile_id = page_views.profile_id

)

select *
from final
