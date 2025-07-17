-- cih_organizations_jira_issues

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with jiras as (
    select * from {{ ref('fact_jira_issues') }}
),

next_jira_sla as (
    select
        issue_id,
        sla_start_time,
        sla_goal_duration_hs,
        dateadd('hour', sla_goal_duration_hs, sla_start_time) as next_sla
    from {{ ref('int_jira_deel__slas') }}
    where next_sla > current_date()
    qualify 1 = row_number() over (partition by issue_id order by next_sla asc) -- get only the next SLA date for each jira issue
),

organizations as (
    select
        issue_key,
        cast(contract_organization_id as string) as contract_org,
        cast(ea_redlining_organization_id as string) as ea_redlining_org,
        cast(opsf_org_id as string) as opsf_org
    from jiras
    where
        ea_redlining_organization_id is not null
        or contract_organization_id is not null
        or opsf_org_id is not null
),

issues_org as (
    select
        orgs.issue_key,
        orgs.organization_id
    from organizations
        unpivot (organization_id for org_fields in (contract_org, ea_redlining_org, opsf_org)) as orgs
),

final as (
    select
        org.organization_id,
        fj.oshd_request_type2,
        fj.issue_key,
        fj.project_key,
        fj.issue_summary,
        fj.issue_description,
        fj.reporter_name,
        fj.assignee_name,
        fj.status_name,
        fj.created_at as created_date,
        fj.resolved_at as resolved_date,
        njs.next_sla as sla_date,
        {{ dbt_utils.generate_surrogate_key(['org.organization_id', 'fj.issue_key']) }} as unique_key
    from issues_org as org
        left join jiras as fj
            on org.issue_key = fj.issue_key
        left join next_jira_sla as njs
            on fj.issue_id = njs.issue_id
    group by all
)

select *
from final
