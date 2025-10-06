-- int_sessions_daily

{{ config(
    materialized = 'incremental',
    unique_key = 'unique_key',
    transient = false,
    schema = 'core',
    tags = ['daily']
) }}

with events as (
    select *
    from {{ ref('int_amplitude_events') }}
    where
        event_at::date <= current_date
        and coalesce(is_deel_internal, false) = false
    {% if is_incremental() %} --noqa
        and event_at >= ((select max(event_date) from {{ this }})) --noqa
    {% endif %} --noqa
),

-- Get the first session event
first_sessions as (
    select
        session_id,
        min_by(utm_campaign, session_started_at) as campaign_join_key,
        min_by(utm_source, session_started_at) as traffic_source,
        {{ dbt_utils.generate_surrogate_key(['campaign_join_key', 'traffic_source']) }} as marketing_campaign_unique_key
    from {{ ref('int_amplitude_sessions') }}
    where
        session_started_at::date <= current_date
    {% if is_incremental() %} --noqa
        and session_started_at >= ((select max(event_date) from {{ this }})) --noqa
    {% endif %} --noqa
    group by 1
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
),

countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

organizations as (
    select * from {{ ref('base_organization') }}
),

business_units as (
    select * from {{ ref('stg_seeds_business_units') }}
),

-- Get marketing team/program info for the session
sessions_programs as (
    select
        fs.session_id,
        fs.traffic_source,
        mc.marketing_program,
        mc.marketing_team
    from first_sessions as fs
        left join marketing_campaigns as mc
            on fs.marketing_campaign_unique_key = mc.unique_key
),

aggregated as (
    select
        ep.session_id,
        ep.organization_id,
        ep.user_id,
        ep.event_at::date as event_date,
        coalesce(max(c.deel_region), 'no_region_attributed') as region,
        coalesce(max(c.sub_region), 'no_sub_region_attributed') as sub_region,
        coalesce(bu.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(bu.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        max(coalesce(o.account_owner_segment, 'no_segment_attributed')) as account_owner_segment,
        coalesce(sp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(sp.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        coalesce(sp.traffic_source, 'no_traffic_source_attributed') as traffic_source,
        max(ep.user_id is not null) as is_user_session,
        max(ep.event_area = 'Native') as is_mobile_app_session,
        max(ep.event_type = 'Request a demo - Book a demo') as has_demo_booking,
        max(ep.event_type = 'Request a demo - Book a call') as has_call_booking,
        max(ep.event_type = 'Resources - Download Now') as has_resource_download,
        count(*) as num_events,
        count(distinct ep.page_path) as num_pages_viewed
    from events as ep
        left join countries as c
            on ep.country = c.name
        left join business_units as bu
            on ep.page_product = bu.primary_product_code
        left join organizations as o
            on ep.organization_uuid = o.organization_uuid
        left join sessions_programs as sp
            on ep.session_id = sp.session_id
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['session_id', 'event_date', 'organization_id', 'user_id',
            'primary_product_code']) }} as unique_key,
        *
    from aggregated
)

select * from final
