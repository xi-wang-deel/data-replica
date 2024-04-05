-- int_deel_mobility__process_stage_duration.sql

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['updates.process_id', 'status.process_status_name', 'updates.updated_at']) }} as unique_key,
        updates.process_id,
        status.process_status_name,
        contains(lower(status.process_status_kind), 'final') as is_last_stage,
        updates.updated_at,
        lag(status.process_status_name, 1) over (partition by updates.process_id order by updates.updated_at desc) as next_status,
        lag(updates.updated_at, 1) over (partition by updates.process_id order by updates.updated_at desc) as next_status_updated_at,
        datediff('minutes', updates.updated_at, coalesce(next_status_updated_at, current_timestamp)) as minutes_in_status
    from
        {{ ref('stg_deel_mobility__process_status_updates') }} as updates
        inner join {{ ref('stg_deel_mobility__process_statuses') }} as status
            on updates.process_status_id = status.process_status_id
)

select *
from
    final
