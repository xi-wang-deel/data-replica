-- int_website_sessions

{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    tags = ['bi_daily'],
    on_schema_change = 'sync_all_columns'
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
        session_started_at::timestamp_ltz as session_started_at
    from {{ ref('int_amplitude_sessions') }}
    where session_date >= '2023-08-18'
    {% if is_incremental() %} --noqa
        and session_date >= (select max(session_date) from {{ this }}) - interval '1 day' --noqa
    {% endif %} --noqa
),


-- Legacy data, it is unnecessary to rebuild it with every run
{% if not is_incremental() %}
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
        heap_session_time::timestamp_ltz as session_started_at
    from {{ source('dbt_heap_transformation', 'base_sessions') }}
    where heap_session_time > '2023-01-01'
),
{% endif %}

unioned as (
    {% if not is_incremental() %}
    -- only with full-refresh include Heap
    select * from heap_sessions

    union all
    {% endif %}

    -- always include Amplitude
    select * from amplitude_sessions
),

enriched as (
    select
        session_id,
        device_id,
        session_join_key,
        session_source,
        lower(utm_source) as utm_source,
        lower(utm_medium) as utm_medium,
        lower(utm_campaign) as utm_campaign,
        lower(utm_content) as utm_content,
        lower(utm_term) as utm_term,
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
        {{ dbt_utils.generate_surrogate_key(
            ['session_join_key', 'session_id', 'session_date']
        ) }} as unique_key,
        *
    from enriched
)

select * from final
