-- rpt_pcc_by_payroll_cycle.sql

{{ config(
   materialized = 'table',
   database = env_var('SNOWFLAKE_ANALYTICS_DB'),
   schema = 'payroll',
   tags = ['bi_daily']
) }}


with payroll_cycles_agg as (
    select
        payroll_event_id,
        cycle_start,
        cycle_end,
        count(case when task_state in ('done', 'not_applicable') then unique_key end) as count_tasks_completed,
        count(case when task_state in ('done', 'not_applicable') and date_trunc(day, task_completed_at) <= task_due_at then unique_key end)
            as count_tasks_completed_ontime,
        count(unique_key) as count_total_tasks,
        count(case when task_state in ('done', 'not_applicable') then unique_key end)
        / count(unique_key) as tasks_completion_rate,
        count(case when task_state in ('done', 'not_applicable') and date_trunc(day, task_completed_at) <= task_due_at then unique_key end)
        / count(unique_key) as tasks_completion_ontime_rate,
        max(case when task_template_id = 5 then task_completed_at end) as last_client_submission_timestamp,
        max(case when task_template_id = 9 then task_completed_at end) as last_upload_icp_g2n_timestamp,
        max(case when task_template_id = 19 then task_completed_at end) as last_prm_published_package_timestamp,
        max(case when task_template_id = 29 then task_completed_at end) as last_client_reviewed_timestamp,
        max(case when task_template_id = 28 then task_completed_at end) as last_payment_released_timestamp,
        max(case when task_template_id = 28 then task_due_at end) as payment_released_due_at
    from {{ ref('fact_pcc_tasks') }}
    where task_template_id not in (1, 2, 3, 4)
    group by 1, 2, 3
),


final as (
    select
        payroll_event_id,
        cycle_start,
        cycle_end,
        count_tasks_completed,
        count_tasks_completed_ontime,
        count_total_tasks,
        tasks_completion_rate,
        tasks_completion_ontime_rate,
        coalesce(tasks_completion_rate >= 1, false) as cycle_completed,
        coalesce(tasks_completion_ontime_rate >= 1, false) as cycle_completed_ontime,
        coalesce(date_trunc(day, last_payment_released_timestamp) <= payment_released_due_at, false) as payment_released_ontime,
        datediff(day, last_client_submission_timestamp, last_upload_icp_g2n_timestamp) as days_to_upload_g2n,
        datediff(day, last_client_submission_timestamp, last_prm_published_package_timestamp) as days_to_publish_payroll_packages,
        datediff(day, last_prm_published_package_timestamp, last_client_reviewed_timestamp) as days_to_approve_payroll_packages,
        datediff(day, last_client_submission_timestamp, last_payment_released_timestamp) as days_to_process_payroll_cycles,
        datediff(hour, last_client_submission_timestamp, last_payment_released_timestamp) as hours_to_process_payroll_cycles,
        datediff(day, cycle_start, last_payment_released_timestamp) as days_to_complete_cycle
    from payroll_cycles_agg
)


select *
from final
