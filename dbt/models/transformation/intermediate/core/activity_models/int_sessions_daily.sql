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
    where event_at::date <= current_date
    {% if is_incremental() %}
        and event_at >= (select max(event_date) from {{ this }})
    {% endif %}
),

marketing_programs as (
    select * from {{ ref('int_marketing_programs') }}
),

marketing_campaigns as (
    select
        *,
        -- The logic to determine if a campaign is a searchbrand campaign is unreliable due to ID-like utm_campaign.
        iff(marketing_program = 'paid_brand_search', 'paid_search', marketing_program) as marketing_program_adjusted,
        {{ dbt_utils.generate_surrogate_key(['campaign_join_key', 'utm_source', 'marketing_program_adjusted']) }} as marketing_program_adjusted_key
    from {{ ref('int_tmp_marketing_campaigns') }}
),

-- Get the first session event
first_sessions as (
    select
        session_id,
        lower(utm_campaign) as utm_campaign,
        lower(utm_source) as utm_source,
        -- campaign name part 6 is 'campaign details' of which part 2 is 'target'
        coalesce(split_part(split_part(lower(utm_campaign), '_', 6), '-', 2) = 'abm', false) as is_abm_campaign,
        -- The logic to determine if a campaign is a searchbrand campaign is unreliable due to ID-like utm_campaign from Google
        false as is_searchbrand_type,
        {{ dbt_utils.generate_surrogate_key(['utm_medium', 'is_searchbrand_type', 'is_abm_campaign']) }} as marketing_program_unique_key
    from
        events
    qualify row_number() over (partition by session_id order by event_at asc) = 1
),

-- Get marketing program/team based on the first session event
sessions_programs as (
    select
        fs.session_id,
        mp.marketing_program,
        mp.marketing_team,
        {{ dbt_utils.generate_surrogate_key(['fs.utm_campaign', 'fs.utm_source', 'mp.marketing_program']) }} as marketing_program_adjusted_key
    from
        first_sessions as fs
        inner join marketing_programs as mp
            on fs.marketing_program_unique_key = mp.unique_key
),

/* Get the correct marketing programs from marketing_campaigns;
   particularly for 'paid_brand_search' which were all set to 'paid_search' previously
*/
sessions_programs_fixed as (
    select
        sp.session_id,
        coalesce(mc.marketing_team, sp.marketing_team) as marketing_team,
        coalesce(mc.marketing_program, sp.marketing_program) as marketing_program
    from
        sessions_programs as sp
        left join marketing_campaigns as mc
            on sp.marketing_program_adjusted_key = mc.marketing_program_adjusted_key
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
        left join sessions_programs_fixed as sp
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
