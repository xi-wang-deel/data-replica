-- int_hris_termination_step_duration.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with group_by_step as (
    select
        termination_details_id,
        action,
        is_current_step,
        is_final_step,
        min(created_at) as created_at
    from {{ ref('stg_deel_public__hris_termination_steps') }}
    group by 1,2,3,4
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['termination_details_id', 'action']) }} as unique_key,
        termination_details_id,
        action,
        is_current_step,
        is_final_step,
        created_at,
        case
            when is_current_step = true and is_final_step = false then timestampdiff(minute, created_at, current_timestamp())
            when is_final_step = true then 0
            else timestampdiff(minute, created_at, lead(created_at) over (partition by termination_details_id order by created_at asc))
        end as minutes_in_step
    from group_by_step
)

select *
from final
