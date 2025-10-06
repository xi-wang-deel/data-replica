-- int_workbench_gainsight_tasks.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with gsc_churn_project as (
    select
        task_id,
        max(case when custom_field_name like '%GSID%' then custom_value end) as gsid,
        max(case when custom_field_name = 'Churn reason' then custom_value end) as churn_reason,
        max(case when custom_field_name = 'Org ID' then custom_value end) as organization_id
    from {{ ref('int_ops_workbench_custom_fields') }}
    group by 1
),

churn_reason as (
    select
        wf.organization_id,
        task.name as task_name,
        task.status as task_status,
        task.created_at as task_created_at,
        wf.churn_reason,
        wf.gsid
    from {{ ref('int_ops_workbench_tasks') }} as task
        left join gsc_churn_project as wf
            on task.task_id = wf.task_id
    where
        task.source_type in ('GSC_CC_CHURNED_CLIENTS_AUTOMATED_SURVEY_EMAIL', 'MANUAL_FOLLOW_UP_CALL', 'MANUAL_FOLLOW_UP_CLOSURE_EMAIL')
        and wf.organization_id is not null
        and wf.organization_id != '14450' -- test organization
        and regexp_like(trim(wf.organization_id), '^[0-9]+$')
),

churn_reason_ranked as (
    select
        *,
        -- select the most meaningful churn reason per org, based on priority selection.
        row_number() over (
            partition by organization_id, gsid
            order by
                case
                    -- 1. A valid reason was given
                    when churn_reason not in (
                        'No Churn reason identified',
                        'Disengaged Client - Undisclosed reason'
                    ) then 1
                    -- 2. If only 'Disengaged Client - Undisclosed reason' exists → use that
                    when churn_reason = 'Disengaged Client - Undisclosed reason' then 2
                    -- 3. Else, fallback to 'No Churn reason identified'
                    when churn_reason = 'No Churn reason identified' then 3
                    else 4
                end
        ) as priority_rank
    from churn_reason
),

task_flags as (
    select
        organization_id,
        gsid,
        churn_reason,
        max(task_created_at) as process_completed_at,
        count(*) as total_tasks_sent,
        count(case when task_status in ('COMPLETED', 'CLOSED') then 1 end) as num_completed,
        count(case when task_status in ('COMPLETED', 'CLOSED') and churn_reason is not null then 1 end) as num_completed_with_churn_reason
    from churn_reason_ranked
    where priority_rank = 1
    group by 1, 2, 3
),

workbench_tasks as (
    select
        organization_id,
        gsid,
        trim(replace(split(churn_reason, '-')[0], '"', '')) as gsc_churn_reason,
        trim(replace(split(churn_reason, '-')[1], '"', '')) as gsc_churn_sub_reason,
        process_completed_at,
        -- Event for all tasks marked as closed or completed and churn reason not received
        (
            total_tasks_sent = 3
            and num_completed = 3
            and churn_reason is null
        ) as is_all_tasks_completed_without_churn_reason,
        -- Event for when churn reason is received in one task
        (num_completed_with_churn_reason >= 1) as is_churn_reason_completed
    from task_flags
),

final as (
    select
        organization_id,
        array_agg(gsid) as gsid,
        max(gsc_churn_reason) as gsc_churn_reason,
        max(gsc_churn_sub_reason) as gsc_churn_sub_reason,
        max(process_completed_at) as process_completed_at,
        max(is_all_tasks_completed_without_churn_reason) as is_all_tasks_completed_without_churn_reason,
        max(is_churn_reason_completed) as is_churn_reason_completed
    from workbench_tasks
    group by 1
)

select *
from final
