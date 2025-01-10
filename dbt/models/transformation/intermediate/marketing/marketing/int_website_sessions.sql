-- int_website_sessions.sql
{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
) }}

with amplitude_sessions as (
    select
        session_id,
        device_id,
        session_id::varchar || ' | ' || device_id as session_join_key,
        'amplitude' as session_source,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        utm_place,
        referrer,
        session_date,
        session_started_at
    from {{ ref('int_amplitude_sessions') }}
    where session_date >= '2023-08-18'
),

heap_sessions as (
    select
        heap_session_id as session_id,
        heap_user_id::varchar as device_id,
        heap_user_id::varchar as session_join_key,
        'heap' as session_source,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        utm_place,
        referrer,
        heap_session_time::date as session_date,
        heap_session_time as session_started_at
    from {{ source('dbt_heap_transformation', 'base_sessions') }}
    where heap_session_time > '2023-01-01'
),

unioned as (
    select * from amplitude_sessions
    union all
    select * from heap_sessions
),

enriched as (
    select
        session_id,
        device_id,
        session_join_key,
        session_source,
        case
            when utm_source is not null
                then lower(utm_source)
            when referrer is null
                then 'direct'
            when referrer like '%google%'
                then 'google'
            when referrer like '%bing%'
                then 'bing'
        end as utm_source,
        case
            when utm_medium is not null
                then lower(utm_medium)
            when
                referrer like '%google%'
                or referrer like '%bing%'
                then 'organic'
        end as utm_medium,
        lower(utm_campaign) as utm_campaign,
        lower(utm_content) as utm_content,
        lower(utm_term) as utm_term,
        case
            when utm_term ilike any ('%eor%', '%employer of record%') then 'eor'
            when utm_term ilike any ('%contractor%', '%freelancer%') then 'ic'
            when utm_term ilike '%payroll%' then 'gp'
            when utm_term ilike '%visa%' then 'mob'
            when utm_term ilike '%peo%' then 'peo'
        end as utm_term_product,
        case
            when utm_term ilike any ('%eor%', '%employer of record%') then 'eor'
            when utm_term ilike any ('%contractor%', '%freelancer%') then 'contractor'
            when utm_term ilike '%payroll%' then 'payroll'
            when utm_term ilike '%visa%' then 'mobility'
            when utm_term ilike '%peo%' then 'incubation'
        end as utm_term_business_unit,
        lower(utm_place) as utm_place,
        referrer,
        session_date,
        session_started_at
    from unioned
    /* filter out braze to avoid double counting in int_attribution_touchpoints */
    where utm_source != 'braze'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['session_join_key',
            'session_id',
            'session_date'
        ]
        ) }} as unique_key,
        *
    from enriched
)

select * from final
