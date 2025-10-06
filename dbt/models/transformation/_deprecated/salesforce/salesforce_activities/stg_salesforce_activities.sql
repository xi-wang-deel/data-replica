{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'salesforce',
    tags = ['salesforce'],
    unique_key = 'unique_activity_key',
    on_schema_change='append_new_columns',
    enabled = false
) }}

with events_input as (
    select
        'Event' as activity_category,
        ev.event_id as activity_id,
        {{ dbt_utils.generate_surrogate_key(['activity_category', 'activity_id']) }} as unique_activity_key,
        ev.created_by_id,
        ev.created_date,
        ev.last_modified_by_id,
        ev.last_modified_date,
        ev.end_date_time,

        ev.who_id,
        ev.what_id,
        ev.who_count,
        ev.what_count,
        ev.owner_id,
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
        ev.inbound_product_interest,
        ev.response_status_cp,

        ev._fivetran_synced
    from
        {{ ref('stg_salesforce_events') }} as ev
    where
        ev.is_deleted = false

        {% if is_incremental() %}
            and ev.last_modified_date > (select max(last_modified_date) from {{ this }})
        {% endif %}
),

tasks_input as (
    select
        'Task' as activity_category,
        tt.task_id as activity_id,
        {{ dbt_utils.generate_surrogate_key(['activity_category', 'activity_id']) }} as unique_activity_key,
        tt.created_by_id,
        tt.created_date,
        tt.last_modified_by_id,
        tt.last_modified_date,
        tt.end_date_time,

        tt.who_id,
        tt.what_id,
        tt.who_count,
        tt.what_count,
        tt.owner_id,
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
        tt.inbound_product_interest,
        tt.response_status_cp,

        tt._fivetran_synced
    from
        {{ ref('stg_salesforce_tasks') }} as tt
    where
        tt.is_deleted = false

        {% if is_incremental() %}
            and tt.last_modified_date > (select max(last_modified_date) from {{ this }})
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
    md.activity_category,
    md.activity_id,
    md.unique_activity_key,
    md.created_by_id,
    md.created_date,
    md.end_date_time,
    dateadd(minute, coalesce(md.duration_in_minutes, 0), md.created_date) as end_date,
    lag(end_date) over (partition by md.owner_id, md.what_id order by md.created_date) as prev_end_date_for_owner_and_what,
    timestampdiff(minute, prev_end_date_for_owner_and_what, md.created_date) as gap_in_minutes_between_activities,
    md.last_modified_by_id,
    md.last_modified_date,

    md.who_id,
    md.what_id,
    md.who_count,
    md.what_count,
    md.owner_id,
    assigned.name as assigned,
    md.account_id,
    md.gong_gong_selected_process_c,
    md.system_modstamp,
    md.is_recurrence,
    md.duration_in_minutes,

    md.activity_type,
    md.activity_subtype,
    md.subject,
    md.description,
    md.activity_date,
    md.inbound_product_interest,
    md.response_status_cp,

    md._fivetran_synced

from merged_data as md

    left join {{ source('salesforce','user') }} as assigned
        on md.owner_id = assigned.id
