-- deel_mobility_support_requests.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    enabled = false,
    tags = ['hourly']
  )
}}

with final as (
    select
        sr.id,
        sr.jira_issue_id,
        sr.authorization_id,
        sr.assessment_id,
        a.profile_id as assignee_profile_id,
        rep.profile_id as reporter_profile_id,
        sr.jira_issue_url,
        ji.status_name,
        ji.issue_summary,
        sr.request_type,
        sr.description,
        sr.expiration_date,
        sr.created_at,
        sr.updated_at
    from
        {{ ref("stg_deel_mobility__support_requests") }} as sr
        left join
            {{ ref("stg_deel_mobility__profiles") }} as a
                on a.id = sr.assignee_id
        left join
            {{ ref("stg_deel_mobility__profiles") }} as rep
                on rep.id = sr.reporter_id
        left join
            {{ ref("fact_jira_issues") }} as ji
                on ji.issue_id = sr.jira_issue_id
)

select *
from final
