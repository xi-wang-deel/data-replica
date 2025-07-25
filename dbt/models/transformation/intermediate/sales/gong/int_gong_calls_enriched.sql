-- int_gong_calls_enriched.sql
-- tHis is an old model which we are looking to deprecate

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['bi_daily']
) }}

with gong_calls as (
    select *
    from {{ ref('int_gong_conversations') }}
    where is_call
),

gong_users as (
    select *
    from {{ ref('stg_gong_data_cloud__users') }}
),

gong_call_conversation_contexts as (
    select *
    from {{ ref('stg_gong_data_cloud__conversation_contexts') }}
    where object_type = 'opportunity' -- filter for only opportunity objects
),

gong_conversation_trackers as (
    select
        ct.*,
        t.*
    from
        {{ ref('stg_gong_data_cloud__conversation_trackers') }} as ct
        left join {{ ref('stg_gong_data_cloud__trackers') }} as t
            on ct.tracker_id = t.tracker_id
),

final as ( -- join call data to objects to get opp id, bring in tracker and phrase info per call, max aggregation used to remove duplicates due to multiple opps tied to a call
    select
        {{ dbt_utils.generate_surrogate_key(['gc.conversation_id', 'gcco.object_id', 'gct.tracker_type', 'gct.tracker_name']) }} as unique_key,
        gc.conversation_id,
        gcco.object_id as opportunity_id,
        gu.email_address,
        gct.tracker_type as call_tracker_type,
        gct.tracker_name as call_tracker_name,
        gc.conversation_start_date,
        max(gct.tracker_count) as count_call_tracker -- use max aggregation as its more efficient than avg
    from
        gong_calls as gc
        inner join gong_users as gu
            on gc.owner_id = gu.user_id
        left join gong_call_conversation_contexts as gcco
            on gc.conversation_key = gcco.conversation_key
        left join gong_conversation_trackers as gct
            on gc.conversation_key = gct.conversation_key
    group by 1, 2, 3, 4, 5, 6, 7
)

select *
from final
