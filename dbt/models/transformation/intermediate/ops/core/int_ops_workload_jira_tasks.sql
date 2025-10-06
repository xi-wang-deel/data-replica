-- int_ops_workload_jira_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_jira_issues as (
    select
        *,
        lower({{ clean_special_characters('custom_fincrime_ops_case_category') }}) as custom_fincrime_ops_case_category_cleaned,
        lower(replace(custom_gsc_ops_case_category, ' ', '_')) as custom_gsc_ops_case_category_cleaned,
        lower(replace(custom_hrx_ops_case_category, ' ', '_')) as custom_hrx_ops_case_category_cleaned
    from {{ ref('int_jira_deel__issues') }}
),

int_deel_employees as (
    select *
    from {{ ref('int_deel_employees') }}
),

stg_ops_process_changelog as (
    select *
    from {{ ref('stg_google_sheets_deel__ops_process_changelog') }}
    where
        not (jira_tpt_sla is null and jira_trt_sla is null)
),

int_jira_slas as (
    select
        sla.*,
        issues.issue_key
    from {{ ref('int_jira_deel__slas') }} as sla
        inner join int_jira_issues as issues
            on sla.issue_id = issues.issue_id
),

hrx_requests as (
    select
        issue_key::string as issue_id,
        'HR Experience' as team,
        team as operational_unit,
        custom_hrx_ops_case_category_cleaned as task_type,
        null as task_subtype,
        status_name,
        created_at as started_at,
        resolved_at as completed_at,
        assignee_id,
        assignee_email,
        seconds_to_resolution as time_to_complete_calendar_seconds
    from int_jira_issues
    where
        custom_hrx_ops_case_category is not null
),

techops_requests as (
    select
        issue_key::string as issue_id,
        'TechOps' as team,
        team as operational_unit,
        lower(replace(
            coalesce(split(issue_type, 'TechOps - ')[1], oshd_request_type2, 'other'),
            ' ', '_'
        )) as task_type,
        null as task_subtype,
        status_name,
        created_at as started_at,
        resolved_at as completed_at,
        assignee_id,
        assignee_email,
        seconds_to_resolution as time_to_complete_calendar_seconds
    from int_jira_issues
    where
        project_key = 'OSHD'
        and ops_service_help_desk_subgroup = 'TechOps - Product Bug Reporting & Technical Operations Request'
        and coalesce(customfield_16672_deel_payroll_product_line, '') != 'PaySpace Payroll'
),

fincrime_cases as (
    select
        issue_key::string as issue_id,
        'FinCrime' as team,
        team as operational_unit,
        custom_fincrime_ops_case_category_cleaned as task_type,
        null as task_subtype,
        status_name,
        created_at as started_at,
        resolved_at as completed_at,
        assignee_id,
        assignee_email,
        seconds_to_resolution as time_to_complete_calendar_seconds
    from int_jira_issues
    where
        custom_fincrime_ops_case_category is not null
        and custom_fincrime_ops_case_category != 'FTI'
        and sop_team != 'FinCrime Compliance' -- exclude FinCrime Compliance Team
),

fincrime_fti_accounts as (
    select
        i.issue_key::string || ' - ' || (seq.value + 1)::string as issue_id,
        'FinCrime' as team,
        team as operational_unit,
        i.custom_fincrime_ops_case_category_cleaned as task_type,
        null as task_subtype,
        i.status_name,
        i.created_at as started_at,
        i.resolved_at as completed_at,
        i.assignee_id,
        i.assignee_email,
        i.seconds_to_resolution as time_to_complete_calendar_seconds
    from int_jira_issues as i,
        lateral flatten(input => array_generate_range(0, i.fincrime_accounts_count)) as seq
    where i.custom_fincrime_ops_case_category = 'FTI'
),

fintech_operations_cases as (
    select
        issue_key::string as issue_id,
        case
            when sop_team = 'Fintech Support' then 'FinTech'
            when sop_team = 'Payments Operations' then 'FinTech'
        end as team, --reformatting the team name to match the standard (eventually this will be transitioned into a doc
        team as operational_unit,
        lower(replace(
            coalesce(split(issue_type, 'FinTech - ')[1], oshd_request_type2, 'other'),
            ' ', '_'
        )) as task_type,
        null as task_subtype,
        status_name,
        created_at as started_at,
        resolved_at as completed_at,
        assignee_id,
        assignee_email,
        seconds_to_resolution as time_to_complete_calendar_seconds
    from int_jira_issues
    where
        sop_team in ('Fintech Support', 'Payments Operations')
        and issue_type not like 'Credit Control%'
),

gsc_cases as (
    select
        issue_key::string as issue_id,
        'Global Service Center' as team,
        case
            when custom_gsc_ops_case_category_cleaned = 'triage' then 'Payroll Operations'
            when custom_gsc_ops_case_category_cleaned in ('rfp', 'deal_desk') then 'Sales' --map this to teams/tasks in google sheet
            else team
        end as operational_unit,
        custom_gsc_ops_case_category_cleaned as task_type,
        null as task_subtype,
        status_name,
        created_at as started_at,
        resolved_at as completed_at,
        assignee_id,
        assignee_email,
        seconds_to_resolution as time_to_complete_calendar_seconds
    from int_jira_issues
    where
        custom_gsc_ops_case_category_cleaned is not null
),

credit_control_cases as (
    select
        issue_key::string as issue_id,
        'Credit Control' as team,
        team as operational_unit,
        lower(replace(
            replace(
                coalesce(case when contains(oshd_request_type2, 'Deposit Exception') then 'Deposit Exception' end, 'other'),
                ' ', '_'
            ), '-', ''
        )) as task_type,
        null as task_subtype,
        status_name,
        created_at as started_at,
        resolved_at as completed_at,
        assignee_id,
        assignee_email,
        seconds_to_resolution as time_to_complete_calendar_seconds
    from int_jira_issues
    where
        project_key in ('OSHD', 'COHD', 'FNNC', 'RSD', 'CRED')
        and issue_type in ('Credit Control - Credit Control', 'Credit Control - Deel Advance Repayment', 'Credit Control - Escalations')
),

unioned_tasks as (
    select *
    from hrx_requests

    union all

    select *
    from techops_requests

    union all

    select *
    from fincrime_fti_accounts

    union all

    select *
    from fincrime_cases

    union all

    select *
    from fintech_operations_cases

    union all

    select *
    from gsc_cases

    union all

    select *
    from credit_control_cases
),

tasks_with_ranked_slas as (
    select
        tasks.*,
        sla.elapsed_time_business_seconds_open,
        sla.sla_name,
        sla.sla_goal_duration_seconds,
        sla.is_sla_breached,
        sla.sla_category,
        case
            when sla.sla_name = changelog.jira_tpt_sla
                then 1
            when sla.sla_name = 'Total Processing Time - GSC'
                then 2
            when sla.sla_name = 'Department Processing Time'
                then 3
            when sla.sla_name = 'Total Processing Time'
                then 4
            else 5
        end as processing_time_sla_rank,
        case
            when sla.sla_name = changelog.jira_trt_sla
                then 1
            when sla.sla_name = 'Department Resolution Time'
                then 2
            when sla.sla_name = 'Total Resolution Time'
                then 3
            when sla.sla_name = 'Time to resolution'
                then 4
            when sla.sla_name = 'Time to done'
                then 5
            else 6
        end as resolution_time_sla_rank

    from unioned_tasks as tasks

        left join int_jira_slas as sla
            on
                tasks.issue_id = sla.issue_key
                and sla.sla_category in ('total_processing_time', 'total_resolution_time')

        left join stg_ops_process_changelog as changelog
            on
                iff(changelog.granularity = 'sub_process', tasks.task_subtype, tasks.task_type) = changelog.process_join_key
                and tasks.started_at between changelog.effective_from and changelog.effective_to

    qualify
        row_number()
            over (
                partition by tasks.issue_id, sla.sla_category
                order by processing_time_sla_rank, resolution_time_sla_rank, sla.sla_goal_duration_seconds
            )
        = 1
),

tasks_with_aggregated_slas as (
    select
        issue_id,
        assignee_id,
        team,
        operational_unit,
        task_type,
        task_subtype,
        assignee_email,
        status_name,
        started_at,
        completed_at,
        time_to_complete_calendar_seconds,
        max(case when sla_category = 'total_resolution_time' then sla_name end) as resolution_time_sla_name,
        max(case when sla_category = 'total_processing_time' then sla_name end) as processing_time_sla_name,
        max(case when sla_category = 'total_resolution_time' then elapsed_time_business_seconds_open end) as resolution_time_calendar_seconds, -- these are all set to business seconds as calendar seconds is inaccurate
        max(case when sla_category = 'total_processing_time' then elapsed_time_business_seconds_open end) as processing_time_calendar_seconds, -- these are all set to business seconds as calendar seconds is inaccurate
        max(case when sla_category = 'total_resolution_time' then elapsed_time_business_seconds_open end) as resolution_time_business_seconds,
        max(case when sla_category = 'total_processing_time' then elapsed_time_business_seconds_open end) as processing_time_business_seconds,
        max(case when sla_category = 'total_resolution_time' then sla_goal_duration_seconds end) as resolution_time_sla_target_seconds,
        max(case when sla_category = 'total_processing_time' then sla_goal_duration_seconds end) as processing_time_sla_target_seconds,
        max(case when sla_category = 'total_resolution_time' then is_sla_breached end) as is_resolution_time_sla_breached,
        max(case when sla_category = 'total_processing_time' then is_sla_breached end) as is_processing_time_sla_breached

    from tasks_with_ranked_slas

    group by all
),

final as (
    select
        -- IDs
        t.issue_id as task_id,
        t.assignee_id::string as tool_assignee_id,
        e.deel_user_id::string as deel_user_assignee_id,

        -- Strings
        'jira' as tool,
        'issue_key' as task_id_type,
        t.team,
        t.operational_unit,
        t.task_type,
        t.task_subtype,
        t.resolution_time_sla_name,
        t.processing_time_sla_name,
        t.assignee_email,
        t.status_name as tool_status,
        null as country_code, -- TODO: check for each task what country to use

        -- Numerics
        t.time_to_complete_calendar_seconds,
        t.resolution_time_calendar_seconds,
        t.processing_time_calendar_seconds,
        t.resolution_time_business_seconds,
        t.processing_time_business_seconds,
        t.resolution_time_sla_target_seconds,
        t.processing_time_sla_target_seconds,

        -- Timestamps
        t.started_at,
        t.completed_at,
        null as sla_target_at,

        -- Booleans
        iff(t.resolution_time_sla_target_seconds is null, null, true) as is_resolution_time_sla_target_in_business_hours, -- always true as calendar seconds is inaccurate
        iff(t.processing_time_sla_target_seconds is null, null, true) as is_processing_time_sla_target_in_business_hours, -- always true as calendar seconds is inaccurate
        t.is_resolution_time_sla_breached,
        t.is_processing_time_sla_breached,
        null as is_on_time_completion_sla_breached,
        false as was_ai_involved,
        false as was_fully_ai_handled,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 't.task_type', 't.team']) }} as unique_key

    from tasks_with_aggregated_slas as t

        left join int_deel_employees as e
            on t.assignee_id = e.jira_user_id
)

select *
from final
