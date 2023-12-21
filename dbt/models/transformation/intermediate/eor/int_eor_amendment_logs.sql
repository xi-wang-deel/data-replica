-- int_eor_amendment_logs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'transition_log_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with joined_with_timestamps as (
    select

        --primary key
        trans_logs.transition_log_id,

        --ids
        trans_logs.previous_status_id,
        trans_logs.next_status_id,
        trans_logs.amendment_flow_id,

        --strings
        trans_logs.transition as amendment_transition_step,
        statuses_prev.name as previous_status_name,
        statuses_prev.friendly_name_clean as previous_status_friendly_name,
        statuses_prev.parent_friendly_name_clean as previous_parent_status_friendly_name,
        statuses_prev.admin_platform_name as previous_status_admin_platform_name,
        statuses_prev.status_hierarchy as previous_status_hierarchy,
        statuses_next.name as next_status_name,
        statuses_next.friendly_name_clean as next_status_friendly_name,
        statuses_next.parent_friendly_name_clean as next_parent_status_friendly_name,
        statuses_next.admin_platform_name as next_status_admin_platform_name,
        statuses_next.status_hierarchy as next_status_hierarchy,

        --timestamps
        trans_logs.created_at as next_status_timestamp,
        -- Get last timestamp before the current log (see: trans_logs_prev.created_at < trans_logs.created_at)
        max(iff(trans_logs_prev.created_at is not null, trans_logs_prev.created_at, flows.created_at)) as previous_status_timestamp

    from
        {{ ref('stg_deel_eor_experience__amendment_transition_logs') }} as trans_logs

        -- Get data on amendment flow, e.g. when it was created
        left join {{ ref('stg_deel_eor_experience__amendment_flows') }} as flows
            on trans_logs.amendment_flow_id = flows.amendment_id

        -- Get data (e.g. name) on previous status
        left join {{ ref('int_eor_amendment_statuses') }} as statuses_prev
            on trans_logs.previous_status_id = statuses_prev.status_id

        -- Get data (e.g. name) on next status
        left join {{ ref('int_eor_amendment_statuses') }} as statuses_next
            on trans_logs.next_status_id = statuses_next.status_id

        -- Join on previous log to get previous status timestamp (alternative to lag)
        left join {{ ref('stg_deel_eor_experience__amendment_transition_logs') }} as trans_logs_prev
            on
                trans_logs.previous_status_id = trans_logs_prev.next_status_id
                and trans_logs.amendment_flow_id = trans_logs_prev.amendment_flow_id
                and trans_logs_prev.created_at < trans_logs.created_at
    {{ dbt_utils.group_by(16) }} -- noqa
),


final as (
    select
        *,
        datediff(minutes, previous_status_timestamp, next_status_timestamp) as duration_in_minutes,
        round(datediff(minutes, previous_status_timestamp, next_status_timestamp) / 60, 2) as duration_in_hours
    from joined_with_timestamps
)

select *
from final
