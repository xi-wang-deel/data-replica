-- int_mobility_process_stage_duration

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'process_state_duration_id',
    tags = ['hourly', 'mobility']
  )
}}

with status as (
    select
        updates.process_id,
        status.process_status_name,
        contains(lower(status.process_status_kind), 'final') as is_last_stage,
        status.process_status_order,
        updates.created_at,
        updates.updated_at,
        updates.due_date,
        updates.sla_days,
        lag(status.process_status_name, 1) over (partition by updates.process_id order by updates.updated_at desc) as next_status,
        lag(updates.updated_at, 1) over (partition by updates.process_id order by updates.updated_at desc) as next_status_updated_at,
        datediff('minutes', updates.updated_at, coalesce(next_status_updated_at, current_timestamp)) as minutes_in_status,
        coalesce(next_status_updated_at is null and updates.due_date < current_date, false) as is_sla_breached
    from {{ ref('stg_deel_mobility__process_status_updates') }} as updates
        inner join {{ ref('stg_deel_mobility__process_statuses') }} as status
            on updates.process_status_id = status.process_status_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['process_id', 'process_status_name', 'updated_at', 'next_status']) }} as process_state_duration_id,
        process_id,
        process_status_name,
        is_last_stage,
        process_status_order,
        due_date,
        sla_days,
        created_at,
        updated_at,
        next_status,
        next_status_updated_at,
        minutes_in_status,
        is_sla_breached
    from status
    -- qualify to fix the pipeline while the product team fixes issues
    qualify row_number() over (partition by process_id, process_status_name, updated_at, next_status order by updated_at desc) = 1
)

select * from final
