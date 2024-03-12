-- int_jira_escalations_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['daily']
  )
}}

with date_base as ( -- import date values for date spine
    select date
    from {{ ref('dim_date') }}
    where date <= current_date
),

salesforce_user as ( -- Todo: remove this join from this int file and place on jira model
    select
        user_id as sf_user_id,
        email
    from {{ ref('int_salesforce_users_daily') }}
    where
        email is not null
        and partition_date = max_partition_date
),

jira_issues_enriched as (
    select
        ji.*,
        su.sf_user_id as sf_reporter_id
    from
        {{ ref('int_jira_deel__issues') }} as ji
        left join salesforce_user as su
            on ji.reporter_email = su.email
),

cs_jira_escalations as ( -- define CS JIRA metrics by created_date
    select
        issue_id,
        opsf_org_id as organization_id,
        sf_reporter_id,
        reporter_email,
        created_at::date as created_date,
        resolved_at::date as closed_date,
        iff(resolved_at is not null, datediff(DAY, created_date, closed_date), null) as days_to_close, --only captured issues that's closed
        opsf_churn_risk_score
    from jira_issues_enriched
    where
        issue_type in ('Client Escalation', 'Scale Client Escalations')
        and project_key = 'POST'
),

final as ( -- utilize the data spine and different metric CTEs to build out a unified model for all JIRA metrics
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'csje.organization_id', 'csje.sf_reporter_id']) }} as unique_key,
        d.date,
        csje.issue_id,
        csje.organization_id,
        csje.sf_reporter_id,
        csje.opsf_churn_risk_score,
        csje.created_date,
        csje.closed_date,
        csje.days_to_close
    from date_base as d
        inner join cs_jira_escalations as csje -- update from inner join if we bring in more CTEs
            on d.date between csje.created_date and coalesce(csje.closed_date, current_date) -- for issues still open, we need to coalesce

)

select *
from final
