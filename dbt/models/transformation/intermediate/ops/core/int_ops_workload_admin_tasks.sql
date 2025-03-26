-- int_ops_workload_admin_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_eor_contracts as (
    select *
    from {{ ref('int_eor_contracts') }}
),

mobility_tasks as (
    select
        case_id::string as admin_task_id,
        'Immigration & Mobility' as admin_task_team,
        iff(is_application_case, 'visa', 'non-visa') as admin_task_type,
        null as admin_task_subtype,
        created_at as started_at,
        completed_at,
        datediff(hour, created_at, completed_at) as duration_hours
    from {{ ref('int_mobility_cases') }}
    where
        organization_id != '34305' -- not Deel QA
        and case_migration_status = 'original'
),

hrx_onboarding_tasks as (
    select
        eor_contract_id::string as admin_task_id,
        'HR Experience' as admin_task_team,
        'onboarding' as admin_task_type,
        null as admin_task_subtype,
        client_signed_at as started_at,
        eor_signed_ea_at as completed_at,
        datediff(hour, client_signed_at, eor_signed_ea_at) as duration_hours
    from int_eor_contracts
    where client_signed_at is not null
),

hrx_offboarding_tasks as (
    select
        termination_id::string as admin_task_id,
        'HR Experience' as admin_task_team,
        'offboarding' as admin_task_type,
        type as admin_task_subtype,
        created_at as started_at,
        end_date as completed_at,
        iff(end_date is null, null, employee_experience_processing_time_hours) as duration_hours
    from {{ ref('int_eor_termination_flows') }}
),

hrx_amendment_tasks as (
    select
        eor_sow_id::string as admin_task_id,
        'HR Experience' as admin_task_team,
        'amendment' as admin_task_type,
        null as admin_task_subtype,
        created_at as started_at,
        eor_client_signed_at as completed_at,
        iff(eor_client_signed_at is null, null, total_processing_time_hours) as duration_hours
    from {{ ref('int_eor_sow') }}
    where is_initial = false
),

hrx_redline_requests as (
    select
        issue_id::string as admin_task_id,
        'HR Experience' as admin_task_team,
        'redline_request' as admin_task_type,
        null as admin_task_subtype,
        created_at as started_at,
        resolved_at as completed_at,
        hours_to_resolution as duration_hours
    from {{ ref('int_jira_deel__issues') }}
    where
        (issue_type = 'Legal - EA/Redline' or oshd_request_type2 in ('EA Redlines', 'EA Redlines - HRX'))
        and sop_team = 'HR Experience'
),

unioned_tasks as (
    select *
    from mobility_tasks

    union all

    select *
    from hrx_onboarding_tasks

    union all

    select *
    from hrx_offboarding_tasks

    union all

    select *
    from hrx_amendment_tasks

    union all

    select *
    from hrx_redline_requests
),

final as (
    select
        -- IDs
        admin_task_id,

        -- Strings
        admin_task_team,
        admin_task_type,
        admin_task_subtype,

        -- Numerics
        duration_hours

        -- Timestamps
            as started_at,
        completed_at

    from unioned_tasks
)

select *
from final
