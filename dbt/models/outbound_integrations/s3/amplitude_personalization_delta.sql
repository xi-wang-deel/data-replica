-- amplitude_personalization_delta.sql

{{ config(
    materialized = 'table',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_daily']
) }}

with final as (
    select
        uuid,
        city,
        country,
        event_type,
        event_properties,
        user_id,
        user_properties,
        event_time
    from {{ source('amplitude', 'events_100002313') }}
    where true
        and event_type = 'Page View'
        and event_properties['page_domain']::string = 'app.deel.com'
        and event_time >= '{{ var("start_date") }}'
        and event_time < '{{ var("end_date") }}'
)

select *
from final
