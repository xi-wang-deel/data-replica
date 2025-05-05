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

{% set active_support_roles =
    {
     'Customer Support & Services': 'Customer Support Specialist',
     'Customer Support & Services': 'Customer Support Country Specialist',
     'Customer Support & Services': 'Customer Support Client Specialist',
     'FinCrime': 'Fincrime Operations Specialist',
     'FinTech Support': 'Fintech Support Specialist',
     'Payment Operations': 'Payment Operations Specialist'
    }
%}

with internal_department_costs as (
    select
        *,
        case
            when department_tier_3 = 'FinTech Operations'
                then coalesce(nullif(department_tier_4, ''), 'FinTech Other')
            when department_tier_2 in ('Customer Operations', 'Operations')
                then nullif(department_tier_3, '')
            when department_tier_2 in ('Safeguard Global', 'Safeguard Pay')
                then 'Payroll Operations'
            else nullif(department_tier_2, '')
        end as department, -- refactor department to take the org restructure into account
        sum(headcount) over (partition by department, simplified_job_title, base_month) as monthly_role_type_count,
        case
            -- this should obscure any role titles that have less than 3 people working in them by grouping together as "other".
            -- the reason for this is to protect the salary data
            when monthly_role_type_count < 3
                then 'Other'
            else replace(simplified_job_title, 'Payment Operations Associate', 'Payment Operations Specialist') -- hotfix from this https://letsdeel.slack.com/archives/C08E2N8656V/p1744307361589599?thread_ts=1743766318.902079&cid=C08E2N8656V
        end as role_type,
        case
        -- this creates a boolean to indicate whether a role type is actively contributing to workload.
        -- For most teams, this defaults to yes, but for some teams, only a subset of roles are actively contributing
        -- We determine that list in the set variable above.
            {% for dept, role in active_support_roles.items() %}
                when department = '{{ dept }}' and role_type = '{{ role }}' then true
            {% endfor %}
            when department in (
                {% for dept in active_support_roles.keys() %}
                    '{{ dept }}'{% if not loop.last %}, {% endif %}
                {% endfor %}
            ) then false
            else true
        end as is_active_role_type -- TODO: eventually get seed to check what kind of cases each role type works on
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
        {% for tool in task_sources %} --noqa
            count(case when tool = '{{ tool }}' then task_id end) as {{ tool }}_tasks, --noqa
        {% endfor %} --noqa
    from
        int_workload_tasks
    where completed_at is not null
    group by all
),

monthly_headcount as (
    select
        department,
        role_type,
        base_month,
        is_active_role_type,
        sum(headcount) as headcount,
        sum(starters) as new_starters,
        sum(terminated_workers) as terminated_workers,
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

        -- Numerics
        hc.headcount,
        hc.new_starters,
        hc.terminated_workers,
        hc.worker_cost_usd,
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

        -- Dates
        hc.base_month as month,

        -- Booleans
        hc.is_active_role_type

    from
        monthly_headcount as hc
        left join monthly_support_cases as sc
            on
                hc.base_month = sc.closed_month
                and hc.department = sc.case_type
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

        -- Numerics
        1 as headcount,
        0 as new_starters,
        0 as terminated_workers,
        0 as worker_cost_usd,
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

        -- Dates
        ai.closed_month as month,

        -- Booleans
        true as is_active_role_type

    from monthly_ai_cases as ai
),

final as (
    select
        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['month', 'role_type', 'department']) }} as unique_key,

        -- Strings
        department,
        role_type,

        -- Numerics
        headcount,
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

        -- Booleans
        (role_type = 'AI Chat') as is_ai_role,
        is_active_role_type,

        -- Dates
        month

    from joined
)

select *
from final
