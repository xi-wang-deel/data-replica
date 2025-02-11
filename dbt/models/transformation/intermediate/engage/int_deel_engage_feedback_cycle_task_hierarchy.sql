-- int_deel_engage_feedback_cycle_task_hierarchy

{{
  config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with feedback_cycles_with_tasks as (
    select
        feedback_cycles.feedback_cycle_id::varchar as feedback_cycle_id,
        feedback_cycles.company_id,
        feedback_cycles.feedback_cycle_title,
        feedback_cycles.created_at as feedback_cycle_created_at,
        feedback_cycles.updated_at as feedback_cycle_updated_at,
        feedback_cycles.published_at as feedback_cycle_published_at,
        feedback_cycle_tasks.feedback_cycle_task_id,
        feedback_cycle_tasks.company_user_id,
        feedback_cycle_tasks.feedback_cycle_task_type,
        feedback_cycle_tasks.created_at as feedback_cycle_task_created_at,
        feedback_cycle_tasks.updated_at as feedback_cycle_task_updated_at,
        -- feedback cycle tasks completion is binary
        -- if the task is complete, then the percentage is 100
        completions.percentage is not null as is_completed,
        case when completions.percentage is not null then completions.updated_at end as completed_at
    from {{ ref('stg_deel_engage__feedback_cycles') }} as feedback_cycles
        inner join {{ ref('stg_deel_engage__feedback_cycle_company_users') }} as assignments
            on feedback_cycles.feedback_cycle_id = assignments.feedback_cycle_id
        inner join {{ ref('stg_deel_engage__feedback_cycle_tasks') }} as feedback_cycle_tasks
            on assignments.feedback_cycle_company_user_id = feedback_cycle_tasks.feedback_cycle_company_user_id
        left join {{ ref('stg_deel_engage__completions') }} as completions
            on
                feedback_cycle_tasks.feedback_cycle_task_id = completions.completable_id
                and completions.completable_type = 'feedback_cycle_task'
    where feedback_cycles.published_at is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['feedback_cycle_id', 'feedback_cycle_task_id', 'completed_at']) }}
            as unique_key,
        feedback_cycle_id,
        company_id,
        feedback_cycle_title,
        feedback_cycle_created_at,
        feedback_cycle_updated_at,
        feedback_cycle_published_at,
        feedback_cycle_task_id,
        company_user_id,
        feedback_cycle_task_type,
        feedback_cycle_task_created_at,
        feedback_cycle_task_updated_at,
        is_completed,
        completed_at,
        booland_agg(is_completed) over (partition by feedback_cycle_id) as is_feedback_cycle_completed,
        case
            when booland_agg(is_completed) over (partition by feedback_cycle_id)
                then max(completed_at) over (partition by feedback_cycle_id order by feedback_cycle_task_created_at desc)
        end as feedback_cycle_completed_at
    from feedback_cycles_with_tasks
)

select * from final
