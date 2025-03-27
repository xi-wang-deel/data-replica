-- int_deel_engage_review_cycle_task_hierarchy

{{
  config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with review_cycles_with_tasks as (
    select
        review_cycles.review_cycle_id,
        review_cycles.organization_id,
        review_cycles.title as review_cycle_title,
        review_cycles.created_at as review_cycle_created_at,
        review_cycles.updated_at as review_cycle_updated_at,
        review_cycles.published_at as review_cycle_published_at,
        review_cycle_tasks.review_cycle_task_id,
        review_cycle_tasks.owner_hris_organization_user_id,
        review_cycle_tasks.type_slug as review_cycle_task_type,
        review_cycle_tasks.created_at as review_cycle_task_created_at,
        review_cycle_tasks.updated_at as review_cycle_task_updated_at,
        -- review cycle tasks completion is binary
        -- if the task is complete, then the percentage is 100
        completions.percentage is not null as is_completed,
        case when completions.percentage is not null then completions.updated_at end as completed_at
    from {{ ref('stg_deel_hr_suite__review_cycles') }} as review_cycles
        inner join {{ ref('stg_deel_hr_suite__assignments') }} as assignments
            on
                review_cycles.review_cycle_id = assignments.assignable_id
                and assignments.assignable_type = 'reviewcycle'
        inner join {{ ref('stg_deel_hr_suite__review_cycle_tasks') }} as review_cycle_tasks
            on assignments.assignee_hris_organization_user_id = review_cycle_tasks.owner_hris_organization_user_id
        left join {{ ref('stg_deel_hr_suite__completions') }} as completions
            on
                review_cycle_tasks.review_cycle_task_id = completions.completable_id
                and completions.completable_type_slug = 'ReviewCycleTask'
    where review_cycles.published_at is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['review_cycle_id', 'review_cycle_task_id', 'completed_at']) }}
            as unique_key,
        review_cycle_id,
        organization_id,
        review_cycle_title,
        review_cycle_created_at,
        review_cycle_updated_at,
        review_cycle_published_at,
        review_cycle_task_id,
        owner_hris_organization_user_id,
        review_cycle_task_type,
        review_cycle_task_created_at,
        review_cycle_task_updated_at,
        is_completed,
        completed_at,
        booland_agg(is_completed) over (partition by review_cycle_id) as is_review_cycle_completed,
        case
            when booland_agg(is_completed) over (partition by review_cycle_id)
                then max(completed_at) over (partition by review_cycle_id order by review_cycle_task_created_at desc)
        end as review_cycle_completed_at
    from review_cycles_with_tasks
)

select * from final
