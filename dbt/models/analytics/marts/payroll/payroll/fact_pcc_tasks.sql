-- fact_pcc_tasks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with all_tasks as (
    select
        c.cycle_id as payroll_event_id,
        c.cycle_start,
        c.cycle_end,
        p.is_done as phase_done,
        p.started_at as phase_started,
        t.template_id as task_template_id,
        p.phase_order,
        id.phases_name as phase_name,
        id.groups_name as group_name,
        t.task_order,
        id.tasks_name as task_name,
        id.tasks_label as task_label,
        t.state as task_state,
        t.due_at as task_due_at,
        t.created_at as task_created_at,
        t.started_at as task_started_at,
        t.completed_at as task_completed_at,
        t.assigned_to,
        t.completed_by,
        a.action_source,
        pro.name as completed_by_name,
        replace(lower(pro.email), '+prm', '') as completed_by_email,
        ide.job_title as completed_by_title,
        ide.department,
        coalesce(prm.deel_work_email is not null, false) as is_prm,
        coalesce(prm.is_employee_active_now = true, false) as is_prm_active_now,
        row_number() over (partition by c.cycle_id, t.template_id order by t.completed_at desc nulls last, t.created_at desc nulls last) as rank_task
    from {{ ref('stg_deel_payroll_control_center__payroll_tracking_cycles') }} as c
        left join {{ ref('stg_deel_payroll_control_center__payroll_tracking_phases') }} as p
            on c.pcc_payroll_tracking_cycles_id = p.payroll_tracking_id
        left join {{ ref('stg_deel_payroll_control_center__payroll_tracking_phase_tasks') }} as t
            on p.pcc_payroll_tracking_phase_id = t.payroll_tracking_phase_id
        left join {{ ref('stg_deel_payroll_control_center__tracking_task_actions') }} as a
            on t.pcc_payroll_tracking_phase_task_id = a.task_id
        left join {{ ref('pcc_template_ids') }} as id
            on t.template_id = id.tasks_id
        left join {{ ref('stg_deel_public__profile') }} as pro
            on t.completed_by = pro.user_id
        left join {{ ref('int_deel_employees') }} as ide
            on pro.profile_id = ide.deel_profile_id
        left join {{ ref('dim_prm_cfm_countries') }} as prm
            on
                replace(lower(pro.email), '+prm', '') = prm.deel_work_email
                and prm.manager_type ilike 'prm%'
    where t.cycle_version = c.cyclecurrentversion
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id', 'task_template_id']) }} as unique_key,
        payroll_event_id,
        cycle_start,
        cycle_end,
        phase_done,
        phase_started,
        task_template_id,
        phase_order,
        phase_name,
        group_name,
        task_order,
        task_name,
        task_label,
        task_state,
        task_due_at,
        task_created_at,
        task_started_at,
        task_completed_at,
        action_source,
        assigned_to,
        completed_by,
        department,
        is_prm,
        is_prm_active_now,
        completed_by_name,
        completed_by_email,
        completed_by_title
    from all_tasks
    where rank_task = 1
)

select *
from final
