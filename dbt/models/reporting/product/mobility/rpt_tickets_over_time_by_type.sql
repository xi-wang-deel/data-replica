-- rpt_tickets_over_time_by_type.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['daily']
) }}

with wav_tickets as (
    select
        work_a.id,
        work_a.applicant_id,
        contracts.contract_id,
        profile.name as agent_name,
        profile.email as agent_email,
        lower(work_a.status) as status,
        work_a.created_at,
        work_a.wav_decision_date as close_date,
        concat('https://admin.deel.network/mobility/work-authorization-verifications/', work_a.id) as ticket_url
    from {{ ref('deel_mobility_work_authorization_verifications') }} as work_a
        left join {{ ref('dim_contracts') }} as contracts
            on work_a.contract_oid = contracts.contract_oid
        left join {{ ref('dim_profile') }} as profile
            on work_a.agent_profile_id = profile.profile_id
    where work_a.created_at >= '2023-03-13'
),

via_tickets as (
    select
        work_a.id,
        work_a.applicant_id,
        contracts.contract_id,
        profile.name as agent_name,
        profile.email as agent_email,
        lower(work_a.status) as status,
        work_a.created_at,
        work_a.via_decision_date as close_date,
        concat('https://admin.deel.network/mobility/visa-immigration-assessments/', work_a.id) as ticket_url
    from {{ ref('deel_mobility_visa_immigration_assessments') }} as work_a
        left join {{ ref('dim_contracts') }} as contracts
            on work_a.contract_oid = contracts.contract_oid
        left join {{ ref('dim_profile') }} as profile
            on work_a.agent_profile_id = profile.profile_id
    where work_a.created_at >= '2023-03-13'
),

visas_tickets as (
    select
        applications.visa_application_id,
        applications.applicant_id,
        applications.contract_id,
        profile.name as agent_name,
        profile.email as agent_email,
        lower(applications.status) as status,
        applications.created_at,
        applications.visa_application_decision_date as close_date,
        concat('https://admin.deel.network/mobility/visa-applications/', applications.visa_application_id) as ticket_url
    from {{ ref('deel_mobility_visa_applications') }} as applications
        left join {{ ref('dim_profile') }} as profile
            on applications.agent_profile_id = profile.profile_id
    where applications.created_at >= '2023-03-13'
),

jira_tickets as (
    select
        issue_id,
        null as applicant_id,
        null as contract_id,
        assignee_name as agent_name,
        assignee_email as agent_email,
        lower(status_category) as status,
        project_key,
        case
            when gm_request_type is null then 'other'
            when gm_request_type = 'WAV' then 'Document Review'
            when gm_request_type = 'VIA' then 'Assessment'
            when gm_request_type = 'Visa To Do' then 'Application'
            else lower(gm_request_type)
        end as process,
        created_at,
        resolved_at as close_date,
        concat('https://letsdeel.atlassian.net/browse/', issue_key) as ticket_url,
        reporter_name
    from {{ ref('int_jira_deel__issues') }}
    where
        (project_key = 'GM' or project_key = 'GMSD')
        or (issue_type like (
            cast('%' as varchar) || cast(replace(replace(replace('Immigration and Mobility', '^', '^^'), '%', '^%'), '_', '^_') as varchar)
            || cast('%' as varchar)
        ) escape '^')
        and assignee_name is not null
        and created_at >= '2023-03-13'
),

processes as (
    select
        process.process_id,
        contracts.contract_id,
        cases.applicant_id,
        profile.name as agent_name,
        profile.email as agent_email,
        lower(process.process_status_name) as status,
        case
            when process.process_type_name = 'WORK_AUTHORIZATION_VERIFICATION' then 'Document Review'
            when process.process_type_name = 'VISA_IMMIGRATION_ASSESSMENT' then 'Assessment'
            when process.process_type_name = 'VISA_APPLICATION' then 'Application'
        end as process_type,
        process.created_at,
        process.closed_at,
        concat('https://admin.deel.network/mobility/case-management/cases/', cases.case_id) as ticket_url
    from
        {{ ref('deel_mobility_processes') }} as process
        left join {{ ref('deel_mobility_cases') }} as cases
            on process.case_id = cases.case_id
        left join {{ ref('dim_profile') }} as profile
            on process.gm_agent_id::varchar = profile.profile_id::varchar
        left join {{ ref('dim_contracts') }} as contracts
            on cases.contract_oid = contracts.contract_oid
),

final as (
    select
        cast(id as string) as id,
        applicant_id,
        contract_id,
        agent_name,
        agent_email,
        'platform' as type,
        'Document Review' as process,
        null as project_key,
        ticket_url,
        status,
        null as reporter_name,
        cast(created_at as date) as created_date,
        cast(close_date as date) as close_date
    from wav_tickets

    union

    select
        cast(id as string) as id,
        applicant_id,
        contract_id,
        agent_name,
        agent_email,
        'platform' as type,
        'Assessment' as process,
        null as project_key,
        ticket_url,
        status,
        null as reporter_name,
        cast(created_at as date) as created_date,
        cast(close_date as date) as close_date
    from via_tickets

    union

    select
        cast(visa_application_id as string) as id,
        applicant_id,
        contract_id,
        agent_name,
        agent_email,
        'platform' as type,
        'Application' as process,
        null as project_key,
        ticket_url,
        status,
        null as reporter_name,
        cast(created_at as date) as created_date,
        cast(close_date as date) as close_date
    from visas_tickets

    union

    select
        cast(issue_id as string) as id,
        applicant_id,
        contract_id,
        agent_name,
        agent_email,
        'jira' as type,
        process,
        project_key,
        ticket_url,
        status,
        reporter_name,
        cast(created_at as date) as created_date,
        cast(close_date as date) as close_date
    from jira_tickets

    union

    select
        cast(process_id as string) as process_id,
        applicant_id,
        contract_id,
        agent_name,
        agent_email,
        'cases' as type,
        process_type,
        null as project_key,
        ticket_url,
        status,
        null as reporter_name,
        cast(created_at as date) as created_date,
        cast(closed_at as date) as close_date
    from
        processes
)

select
    {{ dbt_utils.generate_surrogate_key(['id', 'type']) }} as unique_key,
    *
from final
