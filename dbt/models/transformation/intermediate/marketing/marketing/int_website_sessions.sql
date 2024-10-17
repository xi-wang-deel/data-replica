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

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['session_join_key',
            'session_id',
            'session_date'
        ]
        ) }} as unique_key,
        *
    from unioned
)

select * from final
