-- fact_ops_headcount_support_rate.sql

{{
  config(
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'ops',
    tags = ['daily', 'people']
  )
}}

{% set channel_categories = dbt_utils.get_column_values(
        table=ref('int_zendesk_support_deel__support_cases'),
        column='via_channel_category'
    )
%}

{% set task_sources = dbt_utils.get_column_values(
        table=ref('int_ops_workload_tasks'),
        column='tool'
    )
%}

with fact_ops_deelers_monthly as (
    select *
    from {{ ref('fact_ops_deelers_monthly') }}
),

internal_department_costs as (
    select
        *,
        ops_department as department, -- refactor department to take the org restructure into account
        coalesce(ops_subteam, 'NA') as subteam,
        sum(headcount) over (partition by department, simplified_job_title, subteam, base_month) as monthly_role_type_count,
        case
            -- this should obscure any role titles that have less than 3 people working in them by grouping together as "other".
            -- the reason for this is to protect the salary data
            -- this logic is replicated in the fact_ops_deelers_monthly model and should be moved upstream
            when monthly_role_type_count < 3
                then 'Other'
            else replace(simplified_job_title, 'Payment Operations Associate', 'Payment Operations Specialist') -- hotfix from this https://letsdeel.slack.com/archives/C08E2N8656V/p1744307361589599?thread_ts=1743766318.902079&cid=C08E2N8656V
        end as role_type
    from {{ ref('fact_internal_department_costs') }}
),

support_cases as (
    select *
    from {{ ref('fact_ops_support_cases') }}
    where is_outbound = false
),

int_workload_tasks as (
    select *
    from {{ ref('int_ops_workload_tasks') }}
),

monthly_support_cases as (
    select
        date_trunc('month', closed_at) as closed_month,
        case_type,
        count(*) as support_cases,
        sum(conversation_ai_cost_usd) as ai_cost_usd,
        {% for channel in channel_categories %} --noqa
            count(case when replace(channel_category, 'zendesk_') = '{{ channel }}' then root_ticket_id end) as {{ channel }}_support_cases, --noqa
        {% endfor %} --noqa
    from
        support_cases
    where support_case_closed_by = 'agent' --only ZD cases
    group by all
),

monthly_ai_cases as (
    select
        date_trunc(month, closed_at) as closed_month,
        'Customer Support & Services' as department,
        'AI Chat' as role_type,
        sum(conversation_ai_cost_usd) as ai_cost_usd,
        count(*) as ai_support_cases
    from support_cases
    where
        support_case_closed_by = 'AI'
        and closed_at is not null
    group by all
),

monthly_workload_tasks as (
    select
        date_trunc(month, completed_at) as completed_month,
        team,
        count(task_id) as all_tasks,
        {% for tool in task_sources %} --noqa
            count(case when tool = '{{ tool }}' then task_id end) as {{ tool }}_tasks, --noqa
        {% endfor %} --noqa
    from
        int_workload_tasks
    where completed_at is not null and not was_fully_ai_handled
    group by all
),

monthly_ai_workload_tasks as (
    select
        date_trunc(month, completed_at) as completed_month,
        team,
        'AI Automation' as role_type,
        count(task_id) as all_ai_tasks,
        {% for tool in task_sources %} --noqa
            count(case when tool = '{{ tool }}' then task_id end) as {{ tool }}_ai_tasks, --noqa
        {% endfor %} --noqa
    from
        int_workload_tasks
    where completed_at is not null and was_fully_ai_handled
    group by all
),

monthly_headcount as (
    select
        ops_department as department,
        coalesce(ops_subteam, 'NA') as subteam,
        role_type,
        base_month,
        is_active_role_type,
        count_if(is_active_end_of_month_or_now) as headcount,
        count_if(was_hired_this_month) as new_starters,
        count_if(was_terminated_this_month) as terminated_workers,
        case
            -- align department naming with support case_type mapping
            -- TODO(CE mapping): Replace this hardcoded mapping with a central, scalable mapping source
            -- in line with the pending TODO in `int_zendesk_support_deel__support_cases` (move mapping
            -- to a ZD GSheet or shared reference model). This is a temporary stopgap to restore the join.
            when ops_department = 'Customer Experience' then 'Customer Support & Services'
            else ops_department
        end as case_type_department
    from
        fact_ops_deelers_monthly
    group by all
),

monthly_worker_cost as (
    select
        department,
        subteam,
        base_month,
        role_type,
        sum(headcount) as worker_cost_headcount,
        sum(worker_cost_usd) as worker_cost_usd
    from
        internal_department_costs
    where department_top_level = 'COGS'
    group by all
),

joined as (
    select
        -- Strings
        hc.department,
        hc.role_type,
        hc.subteam,

        -- Numerics
        hc.headcount,
        hc.new_starters,
        hc.terminated_workers,
        cost.worker_cost_usd,
        cost.worker_cost_headcount,
        coalesce(sc.ai_cost_usd, 0) as total_ai_cost_usd,
        count_if(hc.is_active_role_type) over (partition by hc.base_month, hc.department) as monthly_active_roles_per_department,
        coalesce(sc.support_cases, 0) as support_cases,
        coalesce(sc.email_support_cases, 0) as email_support_cases,
        coalesce(sc.native_messaging_support_cases, 0) as native_messaging_support_cases,
        coalesce(sc.voice_support_cases, 0) as voice_support_cases,
        coalesce(sc.slack_support_cases, 0) as slack_support_cases,
        coalesce(sc.social_media_support_cases, 0) as social_media_support_cases,
        coalesce(sc.mobile_support_cases, 0) as mobile_support_cases,
        coalesce(sc.wechat_support_cases, 0) as wechat_support_cases,
        coalesce(sc.google_rcs_support_cases, 0) as google_rcs_support_cases,
        coalesce(tasks.admin_tasks, 0) as admin_tasks,
        coalesce(tasks.zendesk_tasks, 0) as zendesk_tasks,
        coalesce(tasks.jira_tasks, 0) as jira_tasks,
        coalesce(tasks.workbench_tasks, 0) as workbench_tasks,
        coalesce(tasks.slack_tasks, 0) as slack_tasks,
        coalesce(tasks.prm_portal_tasks, 0) as prm_portal_tasks,
        coalesce(tasks.all_tasks, 0) as tasks,

        -- Dates
        hc.base_month as month,

        -- Booleans
        hc.is_active_role_type

    from
        monthly_headcount as hc
        left join monthly_worker_cost as cost
            on
                hc.base_month = cost.base_month
                and hc.department = cost.department
                and hc.subteam = cost.subteam
                and hc.role_type = cost.role_type
        left join monthly_support_cases as sc
            on
                hc.base_month = sc.closed_month
                and hc.case_type_department = sc.case_type
                and hc.is_active_role_type = true -- only want support cases for active role types
        left join monthly_workload_tasks as tasks
            on
                hc.base_month = tasks.completed_month
                and hc.department = tasks.team

    where
        hc.department is not null

    union all

    select
        -- Strings
        ai.department,
        ai.role_type,
        null as subteam,

        -- Numerics
        1 as headcount,
        0 as new_starters,
        0 as terminated_workers,
        0 as worker_cost_usd,
        1 as worker_cost_headcount,
        coalesce(ai.ai_cost_usd, 0) as total_ai_cost_usd,
        1 as monthly_active_roles_per_department,
        coalesce(ai.ai_support_cases, 0) as support_cases,
        0 as email_support_cases,
        0 as native_messaging_support_cases,
        0 as voice_support_cases,
        0 as slack_support_cases,
        0 as social_media_support_cases,
        0 as mobile_support_cases,
        0 as wechat_support_cases,
        0 as google_rcs_support_cases,
        0 as admin_tasks,
        0 as zendesk_tasks,
        0 as jira_tasks,
        0 as workbench_tasks,
        0 as slack_tasks,
        0 as prm_portal_tasks,
        0 as tasks,

        -- Dates
        ai.closed_month as month,

        -- Booleans
        true as is_active_role_type

    from monthly_ai_cases as ai

    union all

    select
        -- Strings
        ai_tasks.team as department,
        ai_tasks.role_type,
        null as subteam,

        -- Numerics
        1 as headcount,
        0 as new_starters,
        0 as terminated_workers,
        0 as worker_cost_usd,
        1 as worker_cost_headcount,
        0 as total_ai_cost_usd,
        1 as monthly_active_roles_per_department,
        0 as support_cases,
        0 as email_support_cases,
        0 as native_messaging_support_cases,
        0 as voice_support_cases,
        0 as slack_support_cases,
        0 as social_media_support_cases,
        0 as mobile_support_cases,
        0 as wechat_support_cases,
        0 as google_rcs_support_cases,
        ai_tasks.admin_ai_tasks as admin_tasks,
        ai_tasks.zendesk_ai_tasks as zendesk_tasks,
        ai_tasks.jira_ai_tasks as jira_tasks,
        ai_tasks.workbench_ai_tasks as workbench_tasks,
        ai_tasks.slack_ai_tasks as slack_tasks,
        ai_tasks.prm_portal_ai_tasks as prm_portal_tasks,
        ai_tasks.all_ai_tasks as tasks,

        -- Dates
        ai_tasks.completed_month as month,

        -- Booleans
        true as is_active_role_type

    from monthly_ai_workload_tasks as ai_tasks
),

final as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['month', 'role_type', 'department', 'subteam']) }} as unique_key,

        -- Strings
        department,
        role_type,
        subteam,

        -- Numerics
        headcount,
        worker_cost_headcount,
        new_starters,
        terminated_workers,
        worker_cost_usd,
        round(div0(total_ai_cost_usd, monthly_active_roles_per_department), 2) as ai_cost_usd,
        worker_cost_usd + ai_cost_usd as total_cost_usd,
        round(div0(support_cases, monthly_active_roles_per_department), 2) as support_cases,
        round(div0(email_support_cases, monthly_active_roles_per_department), 2) as email_support_cases,
        round(div0(native_messaging_support_cases, monthly_active_roles_per_department), 2) as native_messaging_support_cases,
        round(div0(voice_support_cases, monthly_active_roles_per_department), 2) as voice_support_cases,
        round(div0(slack_support_cases, monthly_active_roles_per_department), 2) as slack_support_cases,
        round(div0(social_media_support_cases, monthly_active_roles_per_department), 2) as social_media_support_cases,
        round(div0(mobile_support_cases, monthly_active_roles_per_department), 2) as mobile_support_cases,
        round(div0(wechat_support_cases, monthly_active_roles_per_department), 2) as wechat_support_cases,
        round(div0(google_rcs_support_cases, monthly_active_roles_per_department), 2) as google_rcs_support_cases,
        round(div0(admin_tasks, monthly_active_roles_per_department), 2) as admin_tasks,
        round(div0(zendesk_tasks, monthly_active_roles_per_department), 2) as zendesk_tasks,
        round(div0(jira_tasks, monthly_active_roles_per_department), 2) as jira_tasks,
        round(div0(workbench_tasks, monthly_active_roles_per_department), 2) as workbench_tasks,
        round(div0(slack_tasks, monthly_active_roles_per_department), 2) as slack_tasks,
        round(div0(prm_portal_tasks, monthly_active_roles_per_department), 2) as prm_portal_tasks,
        round(div0(tasks, monthly_active_roles_per_department), 2) as tasks,

        -- Booleans
        (role_type in ('AI Chat', 'AI Automation')) as is_ai_role,
        is_active_role_type,

        -- Dates
        month

    from joined
)

select *
from final
