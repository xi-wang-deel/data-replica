-- int_eor_amendment_logs_aggregated.sql

{{
  config(
    materialized = 'table',
    unique_key = 'transition_log_aggregate_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

-- Create a unique ID for each transition step done at a specific time for a specific Amendment flow
with logs_with_id as (

    select
        *,
        md5(
            amendment_flow_id || previous_status_timestamp
            || next_status_timestamp || amendment_transition_step
        ) as transition_log_aggregate_id
    from {{ ref('int_eor_amendment_logs') }}

),

-- Get the maximum hierarchy of previous statuses. Later used to filter out parents and focus only on child statuses.
max_previous_status_hierarchies as (

    select
        transition_log_aggregate_id,
        max(previous_status_hierarchy) as max_previous_status_hierarchy
    from logs_with_id
    group by 1

),

-- Get the maximum hierarchy of next statuses. Later used to filter out parents and focus only on child statuses.
max_next_status_hierarchies as (

    select
        transition_log_aggregate_id,
        max(next_status_hierarchy) as max_next_status_hierarchy
    from logs_with_id
    group by 1

),

-- Aggregate logs to show all previous and next statuses in respective arrays, including friendly names
logs_aggregated as (

    select
        logs_with_id.transition_log_aggregate_id,
        logs_with_id.amendment_flow_id,
        logs_with_id.amendment_transition_step,
        logs_with_id.previous_status_timestamp,
        logs_with_id.next_status_timestamp,
        logs_with_id.duration_in_minutes,
        logs_with_id.duration_in_hours,
        array_sort(array_unique_agg(logs_with_id.previous_status_name)) as previous_statuses,
        array_sort(array_unique_agg(logs_with_id.next_status_name)) as next_statuses,
        array_sort(array_unique_agg(logs_with_id.previous_status_friendly_name)) as previous_statuses_friendly,
        array_sort(array_unique_agg(logs_with_id.next_status_friendly_name)) as next_statuses_friendly,
        array_sort(array_unique_agg(logs_with_id.previous_status_admin_platform_name)) as previous_statuses_admin_platform,
        array_sort(array_unique_agg(logs_with_id.next_status_admin_platform_name)) as next_statuses_admin_platform,
        min(logs_with_id.previous_parent_status_friendly_name) as previous_parent_status,
        min(logs_with_id.next_parent_status_friendly_name) as next_parent_status
    from logs_with_id
        inner join max_previous_status_hierarchies as max_psh -- Inner join on hierarchy to consider only "child" statuses
            on
                logs_with_id.transition_log_aggregate_id = max_psh.transition_log_aggregate_id
                and logs_with_id.previous_status_hierarchy = max_psh.max_previous_status_hierarchy
        inner join max_next_status_hierarchies as max_nsh -- Inner join on hierarchy to consider only "child" statuses
            on
                logs_with_id.transition_log_aggregate_id = max_nsh.transition_log_aggregate_id
                and logs_with_id.next_status_hierarchy = max_nsh.max_next_status_hierarchy
    {{ dbt_utils.group_by(7) }} --noqa

),

-- Add the following columns:
--    - previous_statuses_changed_from: Which exact statuses were changed from the previous log
--    - next_statuses_changed_to: What the aforementioned statuses were changed to
specify_statuses_changed as (

    select
        *,
        array_except(previous_statuses_friendly, next_statuses_friendly) as previous_statuses_changed_from,
        array_except(next_statuses_friendly, previous_statuses_friendly) as next_statuses_changed_to
    from logs_aggregated

),

final as (

    select
        --primary key
        transition_log_aggregate_id,

        --ids
        amendment_flow_id,

        --strings
        amendment_transition_step,
        previous_parent_status,
        next_parent_status,

        --numerics
        duration_in_minutes,
        duration_in_hours,

        --timestamps
        previous_status_timestamp,
        next_status_timestamp,

        --semi structured data
        previous_statuses_changed_from,
        next_statuses_changed_to,
        previous_statuses_friendly,
        next_statuses_friendly,
        previous_statuses_admin_platform,
        next_statuses_admin_platform

    from specify_statuses_changed

)

select *
from final
