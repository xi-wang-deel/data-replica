{{ config(
    materialized = 'incremental',
    schema = 'salesforce',
    tags = ['salesforce'],
    unique_key = 'unique_activity_key'
) }}

with events_input as (
    select
        'Event' as activity_category,
        ev.event_id as activity_id,
        {{ dbt_utils.surrogate_key(['activity_category', 'activity_id']) }} as unique_activity_key,
        ev.created_by_id,
        ev.created_date,
        ev.last_modified_by_id,
        ev.last_modified_date,
        ev.designated_assignee_cp_c as assigned,

        ev.who_id,
        ev.what_id,
        ev.who_count,
        ev.what_count,
        ev.owner_id,
        ev.assigned,
        ev.account_id,
        ev.gong_gong_selected_process_c,
        ev.system_modstamp,
        ev.is_recurrence,
        ev.duration_in_minutes,

        ev.type as activity_type,
        ev.event_subtype as activity_subtype,
        ev.subject,
        ev.description,
        ev.activity_date,

        ev._fivetran_synced
    from
        {{ ref('stg_salesforce_events') }} as ev
    where
        ev.is_deleted = false

    {% if is_incremental() %}
        and last_modified_date > (select max(last_modified_date) from {{ this }})
    {% endif %}
),

tasks_input as (
      select
        'Task' as activity_category,
        tt.task_id as activity_id,
        {{ dbt_utils.surrogate_key(['activity_category', 'activity_id']) }} as unique_activity_key,
        tt.created_by_id,
        tt.created_date,
        tt.last_modified_by_id,
        tt.last_modified_date,
        tt.designated_assignee_cp_c as assigned,

        tt.who_id,
        tt.what_id,
        tt.who_count,
        tt.what_count,
        tt.owner_id,
        tt.assigned,
        tt.account_id,
        tt.gong_gong_selected_process_c,
        tt.system_modstamp,
        tt.is_recurrence,
        round(tt.call_duration_in_seconds / 60, 2) as duration_in_minutes,

        tt.type as activity_type,
        tt.task_subtype as activity_subtype,
        tt.subject,
        tt.description,
        tt.activity_date,

        tt._fivetran_synced
    from
        {{ ref('stg_salesforce_tasks') }} as tt
    where
        tt.is_deleted = false

    {% if is_incremental() %}
        and last_modified_date > (select max(last_modified_date) from {{ this }})
    {% endif %}
),

merged_data as (
    select *
    from events_input

    union all

    select *
    from tasks_input
)

select
    activity_category,
    activity_id,
    unique_activity_key,
    created_by_id,
    created_date,
    dateadd(minute, coalesce(duration_in_minutes, 0), created_date) as end_date,
    lag(end_date) over(partition by owner_id, what_id order by created_date) as prev_end_date_for_owner_and_what,
    timestampdiff(minute, prev_end_date_for_owner_and_what, created_date) as gap_in_minutes_between_activities,
    last_modified_by_id,
    last_modified_date,
    assigned,

    who_id,
    what_id,
    who_count,
    what_count,
    owner_id,
    assigned,
    account_id,
    gong_gong_selected_process_c,
    system_modstamp,
    is_recurrence,
    duration_in_minutes,

    activity_type,
    activity_subtype,
    subject,
    description,
    activity_date,

    _fivetran_synced
from merged_data