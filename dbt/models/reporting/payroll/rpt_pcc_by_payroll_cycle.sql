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
        count(case when task_state = 'done' then unique_key end) as count_tasks_completed,
        count(case when task_state != 'not_applicable' then unique_key end) as count_total_tasks,
        count(case when task_label != 'Manual validation' and task_state != 'not_applicable' then unique_key end) as count_automated_tasks,
        count(case when task_state = 'done' then unique_key end)
        / count(case when task_state != 'not_applicable' then unique_key end) as tasks_completion_rate,
        count(case when task_state = 'done' then unique_key end)
        / count(case when task_label != 'Manual validation' and task_state != 'not_applicable' then unique_key end)
            as tasks_auto_completion_rate,
        max(case when task_template_id = 5 then task_completed_at end) as last_client_submission_timestamp,
        max(case when task_template_id = 9 then task_completed_at end) as last_upload_icp_g2n_timestamp,
        max(case when task_template_id = 19 then task_completed_at end) as last_prm_published_package_timestamp,
        max(case when task_template_id = 29 then task_completed_at end) as last_client_reviewed_timestamp
    from {{ ref('fact_pcc_tasks') }}
    group by 1
),


final as (
    select
        payroll_event_id,
        count_tasks_completed,
        count_total_tasks,
        count_automated_tasks,
        tasks_completion_rate,
        tasks_auto_completion_rate,
        coalesce(tasks_completion_rate >= 1, false) as cycle_completed,
        coalesce(tasks_auto_completion_rate >= 1, false) as cycle_auto_completed,
        datediff(day, last_client_submission_timestamp, last_upload_icp_g2n_timestamp) as days_to_upload_g2n,
        datediff(day, last_client_submission_timestamp, last_prm_published_package_timestamp) as days_to_publish_payroll_packages,
        datediff(day, last_prm_published_package_timestamp, last_client_reviewed_timestamp) as days_to_approve_payroll_packages
    from payroll_cycles_agg
)


select *
from final
