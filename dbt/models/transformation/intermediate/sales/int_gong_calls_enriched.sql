-- int_gong_calls_enriched.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with gong_calls as (
    select *
    from {{ ref('stg_gong_data_cloud__calls') }}
    where
        true
        and effective_start_date::date >= '2023-01-01'
        and workspace_id = 6675085528863208102
        and status = 'COMPLETED'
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
        {{ dbt_utils.generate_surrogate_key(['gc.conversation_id', 'gcco.object_id', 'gct.tracker_name']) }} as unique_key,
        gc.conversation_id as call_id,
        gcco.object_id as opportunity_id,
        gu.email_address,
        gct.tracker_type as call_tracker_type,
        gct.tracker_name as call_tracker_name,
        gc.effective_start_date as call_started_date,
        max(gct.count_tracker) as count_call_tracker -- use max aggregation as its more efficient than avg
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
