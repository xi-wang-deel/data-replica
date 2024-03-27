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
        count(case when task_template_id = 5 and task_state in ('done', 'not_applicable') then unique_key end) as count_client_submission_completed,
        count(case when task_template_id = 19 and task_state in ('done', 'not_applicable') then unique_key end) as count_publish_package_completed,
        count(case when task_template_id = 27 and task_state in ('done', 'not_applicable') then unique_key end) as count_publish_payslip_completed,
        count(case when task_template_id = 29 and task_state in ('done', 'not_applicable') then unique_key end)
            as count_client_reivew_package_completed,
        max(case when task_template_id = 9 then task_completed_at end) as last_upload_icp_g2n_timestamp,
        max(case when task_template_id = 12 then task_completed_at end) as last_upload_payslips_timestamp,
        max(case when task_template_id = 19 then task_completed_at end) as last_prm_published_package_timestamp,
        max(case when task_template_id = 21 then task_completed_at end) as last_generate_payout_timestamp,
        max(case when task_template_id = 22 then task_completed_at end) as last_payments_qa_timestamp,
        max(case when task_template_id = 29 then task_completed_at end) as last_client_reviewed_timestamp,
        max(case when task_template_id = 31 then task_completed_at end) as last_payout_approval_timestamp,
        max(case when task_template_id = 27 then task_completed_at end) as last_publish_payslip_timestamp,
        max(case when task_template_id = 28 then task_completed_at end) as last_payment_released_timestamp,
        max(case when task_template_id = 28 then task_due_at end) as payment_released_due_at
    from {{ ref('fact_pcc_tasks') }}
    where task_template_id not in (1, 2, 3, 4)
    group by 1, 2, 3
),

tasks_filter as (
    select
        payroll_event_id,
        cycle_start,
        cycle_end,
        count(case when task_state in ('done', 'not_applicable') then unique_key end) as count_tasks_completed_filtered,
        count(unique_key) as count_total_tasks_filtered,
        count(case when task_state in ('done', 'not_applicable') then unique_key end) / count(unique_key) as task_completion_filtered,
        count(
            case when datediff(day, current_date(), task_due_at) < 0 and task_state not in ('done', 'not_applicable', 'disabled') then unique_key end
        ) as count_overdue_tasks
    from {{ ref('fact_pcc_tasks') }}
    where task_template_id not in (1, 2, 3, 4, 11, 20, 31, 32, 33, 34, 35, 36)
    group by 1, 2, 3

),

final as (
    select
        a.payroll_event_id,
        a.cycle_start,
        a.cycle_end,
        a.count_tasks_completed,
        a.count_tasks_completed_ontime,
        a.count_total_tasks,
        a.tasks_completion_rate,
        a.tasks_completion_ontime_rate,
        f.count_tasks_completed_filtered,
        f.count_total_tasks_filtered,
        f.task_completion_filtered,
        coalesce(f.task_completion_filtered >= 1, false) as cycle_completed_filtered,
        coalesce(a.tasks_completion_rate >= 1, false) as cycle_completed,
        coalesce(f.count_overdue_tasks > 0, false) as cycle_overdue,
        coalesce(a.tasks_completion_ontime_rate >= 1, false) as cycle_completed_ontime,
        coalesce(date_trunc(day, a.last_payment_released_timestamp) <= a.payment_released_due_at, false) as payment_released_ontime,
        coalesce(a.count_client_submission_completed > 0, false) as client_submission_completed,
        coalesce(a.count_publish_package_completed > 0, false) as publish_payroll_package_completed,
        coalesce(a.count_publish_payslip_completed > 0, false) as publish_payslip_completed,
        coalesce(a.count_client_reivew_package_completed > 0, false) as review_payroll_package_completed,
        datediff(day, a.last_client_submission_timestamp, a.last_upload_icp_g2n_timestamp) as days_to_upload_g2n,
        datediff(day, a.last_client_submission_timestamp, a.last_prm_published_package_timestamp) as days_to_publish_payroll_packages,
        datediff(day, a.last_prm_published_package_timestamp, a.last_client_reviewed_timestamp) as days_to_approve_payroll_packages,
        datediff(day, a.last_client_submission_timestamp, a.last_publish_payslip_timestamp) as days_to_process_payroll_cycles,
        datediff(hour, a.last_client_submission_timestamp, a.last_publish_payslip_timestamp) as hours_to_process_payroll_cycles,
        datediff(day, a.last_upload_icp_g2n_timestamp, a.last_upload_payslips_timestamp) as days_icp_g2n_to_upload_payslips,
        datediff(day, a.last_upload_payslips_timestamp, a.last_prm_published_package_timestamp) as days_upload_payslips_to_published_package,
        datediff(day, a.last_prm_published_package_timestamp, a.last_generate_payout_timestamp) as days_published_package_to_generate_payout,
        datediff(day, a.last_generate_payout_timestamp, a.last_publish_payslip_timestamp) as days_generate_payout_to_publish_payslip,
        datediff(day, a.last_prm_published_package_timestamp, a.last_publish_payslip_timestamp) as days_published_package_to_publish_payslip,
        datediff(day, a.last_generate_payout_timestamp, a.last_payout_approval_timestamp) as days_generate_payout_to_approval,
        datediff(day, a.cycle_start, a.last_payment_released_timestamp) as days_to_complete_cycle
    from payroll_cycles_agg as a
        left join tasks_filter as f
            on a.payroll_event_id = f.payroll_event_id
)


select *
from final
