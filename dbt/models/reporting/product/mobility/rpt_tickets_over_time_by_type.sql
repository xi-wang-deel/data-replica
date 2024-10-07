-- rpt_tickets_over_time_by_type.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['daily', 'mobility']
) }}

with jira_tickets as (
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
        end as process_type,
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
            when process.process_type_name in ('VISA_IMMIGRATION_ASSESSMENT', 'ENTITY_ASSESSMENT', 'PRE_HIRE_ASSESSMENT') then 'Assessment'
            when process.process_type_name in ('VISA_APPLICATION', 'BUSINESS_VISA_SUPPORT_LETTER') then 'Application'
        end as process_type,
        process.created_at,
        process.closed_at,
        concat('https://admin.deel.network/mobility/case-management/cases/', cases.case_id) as ticket_url
    from
        {{ ref('fact_mobility_processes') }} as process
        left join {{ ref('fact_mobility_cases') }} as cases
            on process.case_id = cases.case_id
        left join {{ ref('dim_profile') }} as profile
            on process.gm_agent_id::varchar = profile.profile_id::varchar
        left join {{ ref('dim_contracts') }} as contracts
            on cases.contract_oid = contracts.contract_oid
),

union_cte as (
    select
        cast(issue_id as string) as id,
        applicant_id,
        contract_id,
        agent_name,
        agent_email,
        'jira' as type,
        process_type,
        project_key,
        ticket_url,
        status,
        reporter_name,
        created_at::date as created_date,
        close_date as close_date
    from jira_tickets

    union

    select
        process_id::varchar as id,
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
        created_at::date as created_date,
        closed_at::date as close_date
    from processes
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['id', 'type']) }} as unique_key,
        id,
        applicant_id,
        contract_id,
        agent_name,
        agent_email,
        type,
        process_type,
        project_key,
        ticket_url,
        status,
        reporter_name,
        created_date,
        close_date
    from union_cte
)

select * from final
