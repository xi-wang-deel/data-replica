-- int_sessions_daily.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'unique_key',
    transient = false,
    schema = 'core',
    tags = ['daily']
) }}

with events as (
    select *
    from {{ ref('stg_amplitude__events') }}
    where
        event_at::date <= current_date
        {% if is_incremental() %}
            and event_at >= (select max(event_date) from {{ this }})
        {% endif %}
),

marketing_programs as (
    select
        utm_medium,
        utm_source,
        marketing_program,
        marketing_team
    from {{ ref('int_marketing_programs') }}
    qualify row_number() over (partition by utm_medium, utm_source order by marketing_program asc) = 1
),

-- Get marketing program/team based on the first session event
sessions_programs as (
    select
        e.session_id,
        mp.marketing_program,
        mp.marketing_team
    from
        events as e
        inner join marketing_programs as mp
            on
                e.utm_source = mp.utm_source
                and e.utm_medium = mp.utm_medium
    qualify row_number() over (partition by e.session_id order by e.event_at asc) = 1
),

countries as (
    select * from {{ ref('int_country') }}
),

organizations as (
    select * from {{ ref('base_organization') }}
),

business_units as (
    select * from {{ ref('business_units') }}
),

events_product as (-- TODO: replace this mapping with actual product info coming from Amplitude events, not yet implemented
    select
        *,
        split_part(split_part(page_path, '/', 2), '/', 1) as second_page_path,
        split_part(split_part(page_path, '/', 3), '/', 1) as third_page_path,
        split_part(split_part(page_path, '/', 4), '/', 1) as fourth_page_path,
        case
            when
                second_page_path = 'global-payroll' or third_page_path = 'global-payroll' or fourth_page_path = 'global-payroll'
                or second_page_path = 'payroll' or third_page_path = 'payroll' or fourth_page_path = 'payroll'
                then 'gp'
            when second_page_path = 'eor' or third_page_path = 'eor' or fourth_page_path = 'eor' then 'eor'
            when second_page_path = 'peo' or third_page_path = 'peo' or fourth_page_path = 'peo' then 'peo'
            when second_page_path = 'contractors' or third_page_path = 'contractors' or fourth_page_path = 'contractors' then 'ic'
            when
                second_page_path = 'hr' or third_page_path = 'hr' or fourth_page_path = 'hr'
                or second_page_path = 'deel-hr' or third_page_path = 'deel-hr' or fourth_page_path = 'deel-hr'
                then 'dhr'
            when second_page_path = 'deel-it' or third_page_path = 'deel-it' or fourth_page_path = 'deel-it' then 'it'
            when second_page_path = 'us-payroll' or third_page_path = 'us-payroll' or fourth_page_path = 'us-payroll' then 'usp'
            when second_page_path = 'engage' or third_page_path = 'engage' or fourth_page_path = 'engage' then 'eng'
        end as primary_product_code,
        coalesce(organization_uuid, organization_id)::varchar as organization_join_key
    from events
    where is_deel_internal = false or is_deel_internal is null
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
        coalesce(ep.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        max(coalesce(o1.account_owner_segment, o2.account_owner_segment, 'no_segment_attributed')) as account_owner_segment,
        coalesce(sp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(sp.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        max(ep.user_id is not null) as is_user_session,
        max(ep.event_area = 'Native') as is_mobile_app_session,
        max(ep.event_type = 'Request a demo - Book a demo') as has_demo_booking,
        max(ep.event_type = 'Request a demo - Book a call') as has_call_booking,
        max(ep.event_type = 'Resources - Download Now') as has_resource_download,
        count(*) as num_events,
        count(distinct ep.page_path) as num_pages_viewed

    from events_product as ep
        left join countries as c
            on ep.country = c.name
        left join business_units as bu
            on ep.primary_product_code = bu.primary_product_code
        left join organizations as o1
            on ep.organization_join_key = o1.organization_uuid
        left join organizations as o2
            on ep.organization_join_key = o2.organization_uuid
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
