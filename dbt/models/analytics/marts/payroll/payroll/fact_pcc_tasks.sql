-- fact_pcc_tasks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with
-- Pre-staged: completed_by_profile + employee details + is_prm flags
completed_profile as (
    select
        pro.user_id as completed_by,
        pro.name as completed_by_name,
        replace(replace(lower(pro.email), '+prm', ''), '_archived', '') as completed_by_email,
        ide.job_title as completed_by_title,
        ide.department,
        coalesce(prm.deel_work_email is not null, false) as is_prm,
        coalesce(ide.end_date is null, false) as is_prm_active_now
    from {{ ref('stg_deel_public__profile') }} as pro
        left join {{ ref('int_deel_employees') }} as ide
            on pro.profile_id = ide.deel_profile_id
        left join {{ ref('int_prm_cfm_countries') }} as prm
            on
                replace(replace(lower(pro.email), '+prm', ''), '_archived', '') = prm.deel_work_email
                and prm.manager_type ilike 'prm%'
),

-- Pre-staged: assigned profile details
assigned_profile as (
    select
        ta.cycle_id,
        ta.template_id,
        ta.admin_profile_id,
        pro.name as assigned_to_name,
        replace(replace(lower(pro.email), '+prm', ''), '_archived', '') as assigned_to_email
    from {{ ref('stg_deel_public__cycle_task_assignments') }} as ta
        left join {{ ref('stg_deel_public__profile') }} as pro
            on ta.admin_profile_id = pro.profile_id
),

-- Pre-staged: justification details
justifications as (
    select
        jt.tracking_task_id,
        j.reason,
        j.ticket_link,
        j.eta,
        j.justification
    from {{ ref('stg_deel_payroll_control_center__justification_tasks') }} as jt
        left join {{ ref('stg_deel_payroll_control_center__task_overdue_justifications') }} as j
            on jt.justification_id = j.overdue_justifications_id
),

-- All tasks base
all_tasks as (
    select
        c.cycle_id as payroll_event_id,
        c.legal_entity_id,
        c.legal_entity_name,
        c.cycle_start,
        c.cycle_end,
        t.template_id as task_template_id,
        id.phases_name as phase_name,
        id.groups_name as group_name,
        id.tasks_name as task_name,
        t.state as task_state,
        t.due_at as task_due_at,
        t.created_at as task_created_at,
        t.updated_at as task_updated_at,
        t.completed_at as task_completed_at,
        t.completed_by,
        a.action_source,
        cp.completed_by_name,
        cp.completed_by_email,
        cp.completed_by_title,
        cp.department,
        cp.is_prm,
        cp.is_prm_active_now,
        ap.admin_profile_id,
        ap.assigned_to_name,
        ap.assigned_to_email,
        j.reason as justification_reason,
        j.ticket_link as justification_ticket_link,
        j.eta as justification_eta,
        j.justification as overdue_justification,
        row_number() over (
            partition by c.cycle_id, t.template_id
            order by t.completed_at desc nulls last, t.created_at desc nulls last
        ) as rank_task
    from {{ ref('stg_deel_payroll_control_center__payroll_tracking_cycles') }} as c
        left join {{ ref('stg_deel_payroll_control_center__payroll_tracking_tasks') }} as t
            on c.cycle_id = t.payroll_event_id
        left join {{ ref('stg_deel_payroll_control_center__tracking_task_actions') }} as a
            on t.pcc_task_id = a.task_id
        left join {{ ref('pcc_template_ids') }} as id
            on t.template_id = id.tasks_id
        left join completed_profile as cp
            on t.completed_by = cp.completed_by
        left join justifications as j
            on t.pcc_task_id = j.tracking_task_id
        left join assigned_profile as ap
            on t.tracking_cycle_id = ap.cycle_id and t.template_id = ap.template_id
    where t.cycle_version = c.cycle_current_version
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id', 'task_template_id']) }} as unique_key,
        payroll_event_id,
        legal_entity_id,
        legal_entity_name,
        cycle_start,
        cycle_end,
        task_template_id,
        phase_name,
        group_name,
        task_name,
        task_state,
        task_due_at,
        task_created_at,
        task_updated_at,
        task_completed_at,
        action_source,
        completed_by,
        department,
        is_prm,
        is_prm_active_now,
        admin_profile_id as assigned_profile_id,
        assigned_to_name,
        completed_by_name,
        assigned_to_email,
        completed_by_email,
        completed_by_title,
        justification_reason,
        justification_ticket_link,
        justification_eta,
        overdue_justification
    from all_tasks
    where rank_task = 1
)

select *
from final
