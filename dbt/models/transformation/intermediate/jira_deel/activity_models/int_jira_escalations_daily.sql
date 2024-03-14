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
        created_at::date as created_date,
        opsf_org_id as organization_id,
        sf_reporter_id,
        reporter_email,
        count(distinct issue_id) as jira_cs_esc_total,
        count(distinct iff(opsf_churn_risk_score = 'High', issue_id, null)) as jira_cs_esc_high,
        count(distinct iff(opsf_churn_risk_score = 'Medium', issue_id, null)) as jira_cs_esc_med,
        count(distinct iff(opsf_churn_risk_score = 'Low', issue_id, null)) as jira_cs_esc_low,
        avg(days_to_resolution) as jira_cs_esc_avg_days_to_resolution
    from jira_issues_enriched
    where
        issue_type in ('Client Escalation', 'Scale Client Escalations')
        and project_key = 'POST'
    group by 1, 2, 3, 4
),

final as ( -- utilize the data spine and different metric CTEs to build out a unified model for all JIRA metrics
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'csje.organization_id', 'csje.sf_reporter_id']) }} as unique_key,
        d.date,
        csje.organization_id,
        csje.sf_reporter_id,
        csje.jira_cs_esc_total,
        csje.jira_cs_esc_high,
        csje.jira_cs_esc_med,
        csje.jira_cs_esc_low,
        csje.jira_cs_esc_avg_days_to_resolution
    from date_base as d
        inner join cs_jira_escalations as csje -- update from inner join if we bring in more CTEs
            on d.date = csje.created_date

)

select *
from final
