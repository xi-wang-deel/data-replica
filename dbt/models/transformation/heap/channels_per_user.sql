{{config({
    "schema": "heap"
  })
}}

select
    heap_user_id,
    array_agg(channel) WITHIN GROUP (order by heap_session_time::timestamp asc)  channel_array,
    array_agg(heap_session_time) WITHIN GROUP (order by heap_session_time::timestamp asc) channel_time_array,
    array_agg(utm_campaign) WITHIN GROUP (order by heap_session_time::timestamp asc) campaign_array,
    array_agg(utm_content) WITHIN GROUP (order by heap_session_time::timestamp asc) ad_array
from {{ref('base_sessions')}}
group by 1