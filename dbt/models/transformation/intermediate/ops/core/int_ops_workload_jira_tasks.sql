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

hrx_redline_requests as (
    select
        issue_key::string as issue_id,
        'HR Experience' as team,
        team as operational_unit,
        'redline_request' as task_type,
        null as task_subtype,
        created_at as started_at,
        resolved_at as completed_at,
        hours_to_resolution as duration_hours,
        minutes_to_resolution as duration_minutes,
        duration_minutes as processing_minutes
    from int_jira_issues
    where
        (issue_type = 'Legal - EA/Redline' or oshd_request_type2 in ('EA Redlines', 'EA Redlines - HRX'))
        and sop_team = 'HR Experience'
),

techops_requests as (
    select
        issue_key::string as issue_id,
        'TechOps' as team,
        team as operational_unit,
        'internal_escalation' as task_type,
        lower(replace(oshd_request_type2, ' ', '_')) as task_subtype,
        created_at as started_at,
        resolved_at as completed_at,
        hours_to_resolution as duration_hours,
        minutes_to_resolution as duration_minutes,
        duration_minutes as processing_minutes
    from int_jira_issues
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
        hours_to_resolution as duration_hours,
        minutes_to_resolution as duration_minutes,
        duration_minutes as processing_minutes
    from int_jira_issues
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
        i.hours_to_resolution as duration_hours,
        i.minutes_to_resolution as duration_minutes,
        duration_minutes as processing_minutes
    from int_jira_issues as i,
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
        'internal_escalation' as task_type,
        null as task_subtype,
        created_at as started_at,
        resolved_at as completed_at,
        hours_to_resolution as duration_hours,
        minutes_to_resolution as duration_minutes,
        duration_minutes as processing_minutes
    from int_jira_issues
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
        hours_to_resolution as duration_hours,
        minutes_to_resolution as duration_minutes,
        duration_minutes as processing_minutes
    from int_jira_issues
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
        hours_to_resolution as duration_hours,
        minutes_to_resolution as duration_minutes,
        duration_minutes as processing_minutes
    from int_jira_issues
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
        i.hours_to_resolution as duration_hours,
        i.minutes_to_resolution as duration_minutes,
        duration_minutes as processing_minutes
    from int_jira_issues as i,
        lateral flatten(input => array_generate_range(0, i.number_of_questions_processed)) as seq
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
        duration_hours,

        -- Timestamps
        started_at,
        completed_at,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 'task_type']) }} as unique_key

    from unioned_tasks
)

select *
from final
