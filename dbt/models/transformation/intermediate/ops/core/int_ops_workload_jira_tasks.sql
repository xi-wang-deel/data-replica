-- int_ops_workload_jira_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_jira_issues as (
    select
        *,
        lower(replace(custom_fincrime_ops_case_category, ' ', '_')) as custom_fincrime_ops_case_category_cleaned,
        lower(replace(custom_gsc_ops_case_category, ' ', '_')) as custom_gsc_ops_case_category_cleaned
    from {{ ref('int_jira_deel__issues') }}
),

int_jira_slas as (
    select
        *,
        case
            when sla_name = 'Total Processing Time - GSC'
                then 1
            when sla_name = 'Department Processing Time'
                then 2
            when sla_name = 'Total Processing Time'
                then 3
            else 4
        end as processing_time_sla_rank,
        case
            when sla_name = 'Department Resolution Time'
                then 1
            when sla_name = 'Total Resolution Time'
                then 2
            when sla_name = 'Time to resolution'
                then 3
            when sla_name = 'Time to done'
                then 4
            else 5
        end as resolution_time_sla_rank
    from {{ ref('int_jira_deel__slas') }}
    where
        sla_category in ('total_processing_time', 'total_resolution_time')
    qualify
        row_number() over (partition by issue_id, sla_category order by processing_time_sla_rank, resolution_time_sla_rank, sla_goal_duration_seconds)
        = 1
),

jira_issues_and_slas as (
    select
        i.*,
        max(case when s.sla_category = 'total_resolution_time' then s.sla_name end) as resolution_time_sla_name, -- these are all set to business seconds as calendar seconds is inaccurate
        max(case when s.sla_category = 'total_processing_time' then s.sla_name end) as processing_time_sla_name,
        max(case when s.sla_category = 'total_resolution_time' then s.elapsed_time_business_seconds_open end) as resolution_time_calendar_seconds, -- these are all set to business seconds as calendar seconds is inaccurate
        max(case when s.sla_category = 'total_processing_time' then s.elapsed_time_business_seconds_open end) as processing_time_calendar_seconds, -- these are all set to business seconds as calendar seconds is inaccurate
        max(case when s.sla_category = 'total_resolution_time' then s.elapsed_time_business_seconds_open end) as resolution_time_business_seconds,
        max(case when s.sla_category = 'total_processing_time' then s.elapsed_time_business_seconds_open end) as processing_time_business_seconds,
        max(case when s.sla_category = 'total_resolution_time' then s.sla_goal_duration_seconds end) as resolution_time_sla_target_seconds,
        max(case when s.sla_category = 'total_processing_time' then s.sla_goal_duration_seconds end) as processing_time_sla_target_seconds,
        max(case when s.sla_category = 'total_resolution_time' then s.is_sla_breached end) as is_resolution_time_sla_breached,
        max(case when s.sla_category = 'total_processing_time' then s.is_sla_breached end) as is_processing_time_sla_breached
    from int_jira_issues as i
        left join int_jira_slas as s
            on i.issue_id = s.issue_id
    group by all
),

hrx_redline_requests as (
    select
        issue_key::string as issue_id,
        'HR Experience' as team,
        team as operational_unit,
        'redline_request' as task_type,
        null as task_subtype,
        created_at as started_at,
        resolved_at as completed_at,
        seconds_to_resolution as time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_breached,
        is_processing_time_sla_breached,
        resolution_time_sla_name,
        processing_time_sla_name
    from jira_issues_and_slas
    where
        (issue_type = 'Legal - EA/Redline' or oshd_request_type2 in ('EA Redlines', 'EA Redlines - HRX'))
        and sop_team = 'HR Experience'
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
        created_at as started_at,
        resolved_at as completed_at,
        seconds_to_resolution as time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_breached,
        is_processing_time_sla_breached,
        resolution_time_sla_name,
        processing_time_sla_name
    from jira_issues_and_slas
    where
        project_key = 'OSHD'
        and ops_service_help_desk_subgroup = 'TechOps - Product Bug Reporting & Technical Operations Request'
        and customfield_16672_deel_payroll_product_line != 'PaySpace Payroll'
),

fincrime_cases as (
    select
        issue_key::string as issue_id,
        'FinCrime' as team,
        team as operational_unit,
        custom_fincrime_ops_case_category_cleaned as task_type,
        null as task_subtype,
        created_at as started_at,
        resolved_at as completed_at,
        seconds_to_resolution as time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_breached,
        is_processing_time_sla_breached,
        resolution_time_sla_name,
        processing_time_sla_name
    from jira_issues_and_slas
    where
        custom_fincrime_ops_case_category is not null
        and custom_fincrime_ops_case_category != 'FTI'
),

fincrime_fti_accounts as (
    select
        i.issue_key::string || ' - ' || (seq.value + 1)::string as issue_id,
        'FinCrime' as team,
        team as operational_unit,
        i.custom_fincrime_ops_case_category_cleaned as task_type,
        null as task_subtype,
        i.created_at as started_at,
        i.resolved_at as completed_at,
        i.seconds_to_resolution as time_to_complete_calendar_seconds,
        i.resolution_time_calendar_seconds,
        i.processing_time_calendar_seconds,
        i.resolution_time_business_seconds,
        i.processing_time_business_seconds,
        i.resolution_time_sla_target_seconds,
        i.processing_time_sla_target_seconds,
        i.is_resolution_time_sla_breached,
        i.is_processing_time_sla_breached,
        i.resolution_time_sla_name,
        i.processing_time_sla_name
    from jira_issues_and_slas as i,
        lateral flatten(input => array_generate_range(0, i.fincrime_accounts_count)) as seq
    where i.custom_fincrime_ops_case_category = 'FTI'
),

fintech_operations_cases as (
    select
        issue_key::string as issue_id,
        case
            when sop_team = 'Fintech Support' then 'FinTech Support'
            when sop_team = 'Payments Operations' then 'Payment Operations'
        end as team, --reformatting the team name to match the standard (eventually this will be transitioned into a doc
        team as operational_unit,
        lower(replace(
            coalesce(split(issue_type, 'FinTech - ')[1], oshd_request_type2, 'other'),
            ' ', '_'
        )) as task_type,
        null as task_subtype,
        created_at as started_at,
        resolved_at as completed_at,
        seconds_to_resolution as time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_breached,
        is_processing_time_sla_breached,
        resolution_time_sla_name,
        processing_time_sla_name
    from jira_issues_and_slas
    where sop_team in ('Fintech Support', 'Payments Operations')
),

hrx_verification_letters as (
    select
        issue_key::string as issue_id,
        'HR Experience' as team,
        team as operational_unit,
        'verification_letter' as task_type,
        null as task_subtype,
        created_at as started_at,
        resolved_at as completed_at,
        seconds_to_resolution as time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_breached,
        is_processing_time_sla_breached,
        resolution_time_sla_name,
        processing_time_sla_name
    from jira_issues_and_slas
    where project_key = 'COHD' and oshd_request_type2 = 'Verification Letters'
),

gsc_cases as (
    select
        issue_key::string as issue_id,
        'Global Service Center' as team,
        case
            when custom_gsc_ops_case_category_cleaned = 'triage' then 'Payroll'
            when custom_gsc_ops_case_category_cleaned in ('rfp', 'deal_desk') then 'Sales' --map this to teams/tasks in google sheet
            else team
        end as operational_unit,
        custom_gsc_ops_case_category_cleaned as task_type,
        null as task_subtype,
        created_at as started_at,
        resolved_at as completed_at,
        seconds_to_resolution as time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,
        is_resolution_time_sla_breached,
        is_processing_time_sla_breached,
        resolution_time_sla_name,
        processing_time_sla_name
    from jira_issues_and_slas
    where
        custom_gsc_ops_case_category_cleaned is not null
        and custom_gsc_ops_case_category_cleaned != 'rfp'
),

gsc_rfp_questions as (
    select
        i.issue_key::string || ' - ' || (seq.value + 1)::string as issue_id,
        'Global Service Center' as team,
        'Sales' as operational_unit,
        i.custom_gsc_ops_case_category_cleaned as task_type,
        null as task_subtype,
        i.created_at as started_at,
        i.resolved_at as completed_at,
        i.seconds_to_resolution as time_to_complete_calendar_seconds,
        i.resolution_time_calendar_seconds,
        i.processing_time_calendar_seconds,
        i.resolution_time_business_seconds,
        i.processing_time_business_seconds,
        i.resolution_time_sla_target_seconds,
        i.processing_time_sla_target_seconds,
        i.is_resolution_time_sla_breached,
        i.is_processing_time_sla_breached,
        i.resolution_time_sla_name,
        i.processing_time_sla_name
    from jira_issues_and_slas as i,
        lateral flatten(input => array_generate_range(0, i.number_of_questions_in_questionnaire)) as seq
    where i.custom_gsc_ops_case_category_cleaned = 'rfp'
),

unioned_tasks as (
    select *
    from hrx_redline_requests

    union all

    select *
    from hrx_verification_letters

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
    from gsc_rfp_questions
),

final as (
    select
        -- IDs
        issue_id as task_id,

        -- Strings
        'jira' as tool,
        'issue_key' as task_id_type,
        team,
        operational_unit,
        task_type,
        task_subtype,

        -- Numerics
        time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,

        -- Timestamps
        started_at,
        completed_at,

        -- Booleans
        iff(resolution_time_sla_target_seconds is null, null, true) as is_resolution_time_sla_target_in_business_hours, -- always true as calendar seconds is inaccurate
        iff(processing_time_sla_target_seconds is null, null, true) as is_processing_time_sla_target_in_business_hours, -- always true as calendar seconds is inaccurate
        is_resolution_time_sla_breached,
        is_processing_time_sla_breached,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 'task_type']) }} as unique_key

    from unioned_tasks
)

select *
from final
