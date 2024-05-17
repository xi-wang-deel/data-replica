-- base_jira_deel__issues.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

{% set breach_tags = ('TPT_Breached', 'Pending_Requestor_Breached', 'l3-sla-breached',
                      'time_to_first_response_breached', 'total_processing_time_gsc_breached') %}

with issue as (
    select *
    from {{ ref('stg_jira_deel__issue') }}
    where _fivetran_deleted = false
),

jira_user as (
    select *
    from {{ ref('stg_jira_deel__user') }}
),

jira_user_group as (
    select *
    from {{ ref('stg_jira_deel__user_group') }}
),

status as (
    select *
    from {{ ref('stg_jira_deel__status') }}
),

resolution as (
    select *
    from {{ ref('stg_jira_deel__resolution') }}
),

project as (
    select *
    from {{ ref('stg_jira_deel__project') }}
),

project_category as (
    select *
    from {{ ref('stg_jira_deel__project_category') }}
),

priority as (
    select *
    from {{ ref('stg_jira_deel__priority') }}
),

status_category as (
    select *
    from {{ ref('stg_jira_deel__status_category') }}
),

issue_type as (
    select *
    from {{ ref('stg_jira_deel__issue_type') }}
),

request as (
    select *
    from {{ ref('stg_jira_deel__request') }}
),

request_type as (
    select *
    from {{ ref('stg_jira_deel__request_type') }}
),

multiselect_events as (
    {% set field_expressions = [] %}
    {% for tag in breach_tags %}
        {% set field_name = tag.lower().replace('-', '_') ~ "_at" %}
        {% set expression = "min(iff(multi2.value = '" ~ tag ~ "', multi2.time, null)) as " ~ field_name ~ "," %}
        {% do field_expressions.append(expression) %}
    {% endfor %}

    select
        multi2.issue_id,
        {{ field_expressions | join('\n\t') }}
        array_agg(iff(multi2.field_id in ('labels', 'customfield_14706') and multi2.is_active = true, multi2.value, null)) as labels_array,
        min(iff(multi2.field_id = 'customfield_10020' and multi2.value is not null, multi2.time, null)) as first_sprint_added_time

    from
        {{ ref('stg_jira_deel__issue_multiselect_history') }} as multi2
    where multi2.field_id in ('labels', 'customfield_10020', 'customfield_14706')
    group by 1
),

user_group_array as (
    select
        jira_user.id as user_id,
        listagg(jira_user_group.group_name, ', ') as user_groups
    from
        jira_user as jira_user
        left join jira_user_group as jira_user_group
            on jira_user.id = jira_user_group.user_id
    where
        jira_user_group.group_name in (
            'Customer Support', 'product', 'Payroll Managers', 'Sales', 'Customer Success', 'Expansion Operations',
            'FinCrime Operations', 'Business Operation', 'People Team', 'Finance', 'FinTech & Platform Ops', 'Data & Analytics', 'Growth Team',
            'CX App & Automation Ops',
            'Legal Operations',
            'Core Ops',
            'Global Mobility',
            'Employee Experience',
            'HR Experience',
            'Revenue Operations',
            'Technical Operations', 'CS', 'salesss'
        )
    group by 1
),

final as (
    select
        issues.issue_id,
        issues.created_at,
        issues.due_date as due_date,
        issues.key as issue_key,
        issues.summary as issue_summary,
        issues.description as issue_description,
        iff(status_category.name = 'Done', coalesce(issues.resolved, issues.status_category_changed), issues.resolved) as resolved_at,
        issues.parent_id,
        resolution.name as resolution,
        project.key as project_key,
        project.project_name,
        iff(project.name in ('Home', 'Treasury'), 'Product', proca.name) as project_category,
        coalesce(priority.priority, 'No priority') as priority,
        coalesce(priority.priority_order, '5) No priority') as priority_order,
        status_category.name as status_category,
        status.status_name,
        issue_type.issue_type,
        request_type.name as form_name,
        assignee.user_name as assignee_name,
        assignee.email as assignee_email,
        assignee.is_user_account_deactivated as is_assignee_account_deactivated,
        lead.user_name as lead_name,
        reporter.id as reporter_id,
        reporter.user_name as reporter_name,
        reporter.email as reporter_email,
        reporter.is_user_account_deactivated as is_reporter_account_deactivated,
        reporter_groups.user_groups as reporter_groups,
        iff(assignee_user_group.group_name in ('dev'), true, false) as is_user_group_dev,
        iff(reporter_user_group.group_name in ('Employee Experience', 'HR Experience'), true, false) as is_reporter_employee_experience,
        multiselect_events.labels_array,
        multiselect_events.tpt_breached_at,
        multiselect_events.pending_requestor_breached_at,
        multiselect_events.l3_sla_breached_at,
        multiselect_events.time_to_first_response_breached_at,
        multiselect_events.total_processing_time_gsc_breached_at,
        multiselect_events.first_sprint_added_time

    from -- noqa: PRS
        issue as issues
        left join resolution as resolution
            on issues.resolution = resolution.id
        left join project as project
            on issues.project = project.id
        left join project_category as proca
            on project.project_category_id = proca.id
        left join priority as priority
            on issues.priority = priority.id
        left join status as status
            on issues.status = status.id
        left join status_category as status_category
            on status.status_category_id = status_category.id
        left join issue_type as issue_type
            on issues.issue_type = issue_type.id
        left join jira_user as assignee
            on issues.assignee = assignee.id
        left join jira_user as lead
            on project.lead_id = lead.id
        left join jira_user as reporter
            on issues.reporter = reporter.id
        left join jira_user_group as assignee_user_group
            on
                assignee.id = assignee_user_group.user_id
                and lower(assignee_user_group.group_name) = 'dev'
        left join jira_user_group as reporter_user_group
            on
                reporter.id = reporter_user_group.user_id
                and reporter_user_group.group_name in ('Employee Experience', 'HR Experience')
        left join request as request
            on issues.issue_id = request.issue_id
        left join request_type as request_type
            on request.request_type_id = request_type.request_id
        left join user_group_array as reporter_groups
            on issues.reporter = reporter_groups.user_id
        left join multiselect_events as multiselect_events
            on issues.issue_id = multiselect_events.issue_id
)

select *
from final
