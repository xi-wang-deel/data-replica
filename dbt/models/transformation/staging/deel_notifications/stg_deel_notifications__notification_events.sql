-- stg_deel_notifications__notification_events

{{
  config(
    materialized = 'view',
    schema = 'deel_notifications',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['notification_id', 'event_name', 'event_time']) }} as unique_key,
        notification_id,
        event_name,
        event_time as event_at
    from {{ source('deel_notifications_stream', 'notification_events') }}
    qualify row_number() over (partition by unique_key order by event_time) = 1  -- keep the latest event for each notification

)

select *
from final
