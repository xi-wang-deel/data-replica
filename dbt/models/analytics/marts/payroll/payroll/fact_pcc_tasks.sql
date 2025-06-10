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
        pro.name as completed_by_name,
        replace(replace(lower(pro.email), '+prm', ''), '_archived', '') as completed_by_email,
        ide.job_title as completed_by_title,
        ide.department,
        coalesce(prm.deel_work_email is not null, false) as is_prm,
        coalesce(ide.end_date is null, false) as is_prm_active_now,
        j.reason as justification_reason,
        j.ticket_link as justification_ticket_link,
        j.eta as justification_eta,
        j.justification as overdue_justification,
        row_number() over (partition by c.cycle_id, t.template_id order by t.completed_at desc nulls last, t.created_at desc nulls last) as rank_task
    from {{ ref('stg_deel_payroll_control_center__payroll_tracking_cycles') }} as c
        left join {{ ref('stg_deel_payroll_control_center__payroll_tracking_tasks') }} as t
            on c.cycle_id = t.payroll_event_id
        left join {{ ref('stg_deel_payroll_control_center__tracking_task_actions') }} as a
            on t.pcc_task_id = a.task_id
        left join {{ ref('pcc_template_ids') }} as id
            on t.template_id = id.tasks_id
        left join {{ ref('stg_deel_public__profile') }} as pro
            on t.completed_by = pro.user_id
        left join {{ ref('int_deel_employees') }} as ide
            on pro.profile_id = ide.deel_profile_id
        left join {{ ref('int_prm_cfm_countries') }} as prm
            on
                replace(replace(lower(pro.email), '+prm', ''), '_archived', '') = prm.deel_work_email
                and prm.manager_type ilike 'prm%'
        left join {{ ref('stg_deel_payroll_control_center__justification_tasks') }} as jt
            on t.pcc_task_id = jt.tracking_task_id
        left join {{ ref('stg_deel_payroll_control_center__task_overdue_justifications') }} as j
            on jt.justification_id = j.overdue_justifications_id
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
        completed_by_name,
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
