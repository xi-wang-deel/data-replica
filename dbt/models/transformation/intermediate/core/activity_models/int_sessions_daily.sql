-- int_website_sessions.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'unique_key',
    transient = false,
    schema = 'core',
    tags = ['daily']
) }}

with events as (
    select * from {{ ref('stg_amplitude__events') }}
    {% if is_incremental() %}
        where event_at >= (select max(event_date) from {{ this }})
    {% endif %}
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
    where not is_deel_internal
),

aggregated as (
    select
        ep.session_id,
        ep.organization_id,
        ep.user_id,
        ep.event_at::date as event_date,
        max(c.deel_region) as region,
        max(c.sub_region) as sub_region,
        bu.business_unit,
        ep.primary_product_code,
        max(coalesce(o1.account_owner_segment, o2.account_owner_segment)) as account_owner_segment,
        1 as website_sessions,
        max(iff(ep.user_id is not null, 1, 0)) as user_sessions,
        max(iff(ep.event_area = 'Native', 1, 0)) as mobile_app_sessions,
        max(iff(ep.event_type = 'Request a demo - Book a demo', 1, 0)) as demo_booked_sessions,
        max(iff(ep.event_type = 'Request a demo - Book a call', 1, 0)) as call_booked_sessions,
        max(iff(ep.event_type = 'Resources - Download Now', 1, 0)) as resource_download_sessions,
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
