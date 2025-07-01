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

task_flags as (
    select
        organization_id,
        gsid,
        max(churn_reason) as churn_reason,
        max(task_created_at) as process_completed_at,
        count(*) as total_tasks_sent,
        count(case when task_status in ('COMPLETED', 'CLOSED') then 1 end) as num_completed,
        count(case when task_status in ('COMPLETED', 'CLOSED') and churn_reason is not null then 1 end) as num_completed_with_churn_reason
    from churn_reason
    group by 1, 2
),

workbench_tasks as (
    select
        organization_id,
        gsid,
        replace(split(churn_reason, '-')[0], '"', '') as gsc_churn_reason,
        replace(split(churn_reason, '-')[1], '"', '') as gsc_churn_sub_reason,
        process_completed_at,
        -- Event for all tasks marked as closed or completed and churn reason not received
        case when (total_tasks_sent = 3 and num_completed = 3 and churn_reason is null) then true else false end as is_all_tasks_completed_without_churn_reason,
        -- Event for when churn reason is received in one task
        case when num_completed_with_churn_reason >= 1 then true else false end as is_churn_reason_completed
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
