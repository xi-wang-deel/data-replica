-- rpt_tickets_over_time_by_type.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['daily']
) }}

with wav_tickets as (
    select
        id,
        applicant_id,
        lower(status) as status,
        created_at,
        wav_decision_date as close_date,
        concat('https://admin.deel.network/mobility/work-authorization-verifications/', id) as ticket_url
    from {{ ref('deel_mobility_work_authorization_verifications') }}
    where created_at >= '2023-03-13'
),

via_tickets as (
    select
        id,
        applicant_id,
        lower(status) as status,
        created_at,
        via_decision_date as close_date,
        concat('https://admin.deel.network/mobility/visa-immigration-assessments/', id) as ticket_url
    from {{ ref('deel_mobility_visa_immigration_assessments') }}
    where created_at >= '2023-03-13'
),

visas_tickets as (
    select
        visa_application_id,
        applicant_id,
        lower(status) as status,
        created_at,
        visa_application_decision_date as close_date,
        null as ticket_url
    from {{ ref('deel_mobility_visa_applications') }}
    where created_at >= '2023-03-13'
),

jira_tickets as (
    select
        issue_id,
        null as applicant_id,
        lower(status_category) as status,
        project_key,
        case
            when gm_request_type is null then 'other'
            else lower(gm_request_type)
        end as process,
        created_at,
        resolved_at as close_date,
        concat('https://letsdeel.atlassian.net/browse/', issue_key) as ticket_url,
        reporter_name
    from {{ ref('int_jira_deel__issues') }}
    where
        (project_key = 'GM' or project_key = 'GMSD')
        or (issue_type like (cast('%' as varchar) || cast(replace(replace(replace('Immigration and Mobility', '^', '^^'), '%', '^%'), '_', '^_') as varchar)
            || cast('%' as varchar)) escape '^')
        and assignee_name is not null
        and created_at >= '2023-03-13'
),

final as (
    select
        cast(id as string) as id,
        applicant_id,
        'platform' as type,
        'wav' as process,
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
        'platform' as type,
        'via' as process,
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
        'platform' as type,
        'visa' as process,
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
        'jira' as type,
        process,
        project_key,
        ticket_url,
        status,
        reporter_name,
        cast(created_at as date) as created_date,
        cast(close_date as date) as close_date
    from jira_tickets
)

select
    {{ dbt_utils.generate_surrogate_key(['id', 'type']) }} as unique_key,
    *
from final
