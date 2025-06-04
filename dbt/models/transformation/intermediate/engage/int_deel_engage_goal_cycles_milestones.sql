-- int_deel_engage_goal_cycles_milestones.sql

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage'],
    unique_key = 'unique_key'
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['cg.goal_id','c.goal_cycle_id','m.goal_cycle_milestone_id']) }} as unique_key,
        cg.goal_id,
        c.goal_cycle_id,
        c.title as goal_cycle_title,
        m.goal_cycle_milestone_id as milestone_id,
        m.name as milestone_name,
        m.starts_at::date as milestone_start_date,
        m.ends_at::date as milestone_end_date
    from {{ ref('stg_deel_hr_suite__goal_cycles') }} as c
        inner join {{ ref('stg_deel_hr_suite__goal_cycle_goals') }} as cg
            on cg.goal_cycle_id = c.goal_cycle_id
        inner join {{ ref('stg_deel_hr_suite__goal_cycle_milestones') }} as m
            on c.goal_cycle_id = m.goal_cycle_id
)

select * from final
